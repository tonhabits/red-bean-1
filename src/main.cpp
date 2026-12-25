// Red Bean 1 — The Seed
// Version 0.1.0
// Copyright (c) 2026 Muhammad_Afgan.
//
// Experimental sparse expert routing system.
// C++20 standard library only.

#include <algorithm>
#include <array>
#include <charconv>
#include <cstdint>
#include <cstdio>
#include <fstream>
#include <iostream>
#include <limits>
#include <map>
#include <optional>
#include <set>
#include <sstream>
#include <stdexcept>
#include <string>
#include <string_view>
#include <vector>

namespace rb1 {

using Integer = std::int64_t;
using Values = std::vector<Integer>;

constexpr std::size_t MAX_VALUES = 65536;
constexpr std::size_t MAX_INSTRUCTION = 512;
constexpr std::size_t MAX_FEATURES = 16384;
constexpr std::size_t MAX_EXAMPLES = 10000;
constexpr std::size_t MAX_LINE = 1024 * 1024;
constexpr std::size_t MAX_DATA_BYTES = 32 * 1024 * 1024;

constexpr Integer MAX_ABS_VALUE = 1000000;
constexpr Integer MAX_WEIGHT = 1000000;

constexpr std::size_t EXPERT_COUNT = 6;

constexpr std::array<std::string_view, EXPERT_COUNT>
EXPERT_NAMES = {
    "SUM",
    "MIN",
    "MAX",
    "COUNT",
    "RANGE",
    "SQUARE_SUM"
};

using Weights = std::array<Integer, EXPERT_COUNT>;

enum class Expert : std::size_t {
    Sum = 0,
    Min = 1,
    Max = 2,
    Count = 3,
    Range = 4,
    SquareSum = 5
};

std::string trim(const std::string& input) {
    const auto first = input.find_first_not_of(" \t\r\n");

    if (first == std::string::npos) {
        return {};
    }

    const auto last = input.find_last_not_of(" \t\r\n");

    return input.substr(first, last - first + 1);
}

bool read_bounded_line(
    std::istream& input,
    std::string& line
) {
    line.clear();

    char ch = 0;

    while (input.get(ch)) {
        if (ch == '\n') {
            return true;
        }

        if (line.size() >= MAX_LINE) {
            throw std::runtime_error("Input line too large");
        }

        line.push_back(ch);
    }

    if (input.bad()) {
        throw std::runtime_error("Stream read failed");
    }

    return !line.empty();
}

Integer parse_integer(const std::string& text) {
    Integer value = 0;

    const char* begin = text.data();
    const char* end = text.data() + text.size();

    const auto result = std::from_chars(
        begin,
        end,
        value
    );

    if (result.ec != std::errc{} ||
        result.ptr != end) {
        throw std::runtime_error(
            "Invalid integer: " + text
        );
    }

    return value;
}

unsigned char read_u8(std::istream& input) {
    char value = 0;

    if (!input.get(value)) {
        throw std::runtime_error(
            "Truncated RB1W1 data"
        );
    }

    return static_cast<unsigned char>(value);
}

std::uint16_t read_u16_le(std::istream& input) {
    const unsigned char low = read_u8(input);
    const unsigned char high = read_u8(input);

    return static_cast<std::uint16_t>(
        low | (static_cast<std::uint16_t>(high) << 8)
    );
}

std::set<std::string> features(
    const std::string& instruction
) {
    if (instruction.size() > MAX_INSTRUCTION) {
        throw std::runtime_error(
            "Instruction too long"
        );
    }

    std::set<std::string> result;
    std::string token;

    const auto flush = [&]() {
        if (!token.empty()) {
            result.insert(token);
            token.clear();
        }
    };

    for (unsigned char c : instruction) {
        if (c >= 'A' && c <= 'Z') {
            token.push_back(
                static_cast<char>(c - 'A' + 'a')
            );
        } else if (
            (c >= 'a' && c <= 'z') ||
            (c >= '0' && c <= '9') ||
            c == '_'
        ) {
            token.push_back(static_cast<char>(c));
        } else {
            flush();
        }
    }

    flush();

    return result;
}

void validate_values(const Values& values) {
    if (values.empty()) {
        throw std::runtime_error(
            "Empty input sequence"
        );
    }

    if (values.size() > MAX_VALUES) {
        throw std::runtime_error(
            "Too many input values"
        );
    }

    for (Integer value : values) {
        if (value < -MAX_ABS_VALUE ||
            value > MAX_ABS_VALUE) {
            throw std::runtime_error(
                "Input value outside supported range"
            );
        }
    }
}

Values parse_numbers(const std::string& text) {
    std::string normalized = text;

    for (char& c : normalized) {
        if (c == ',') {
            c = ' ';
        }
    }

    std::istringstream input(normalized);

    Values values;
    std::string token;

    while (input >> token) {
        if (values.size() >= MAX_VALUES) {
            throw std::runtime_error(
                "Numeric sequence too large"
            );
        }

        values.push_back(parse_integer(token));
    }

    validate_values(values);

    return values;
}

// PBM P1 parser.
//
// Visual representation:
// Every image row becomes one numeric feature:
// the number of black pixels in that row.
//
// This is a basic visual measurement encoder,
// not general-purpose image understanding.

Values parse_pbm(std::istream& input) {
    std::string token;
    std::size_t bytes_read = 0;

    const auto next_token = [&]() -> std::string {
        std::string result;
        bool comment = false;

        char c = 0;

        while (input.get(c)) {
            ++bytes_read;

            if (bytes_read > MAX_DATA_BYTES) {
                throw std::runtime_error(
                    "PBM input exceeds byte budget"
                );
            }

            if (comment) {
                if (c == '\n') {
                    comment = false;
                }

                continue;
            }

            if (c == '#') {
                comment = true;

                if (!result.empty()) {
                    while (input.get(c)) {
                        ++bytes_read;

                        if (bytes_read > MAX_DATA_BYTES) {
                            throw std::runtime_error(
                                "PBM input too large"
                            );
                        }

                        if (c == '\n') {
                            break;
                        }
                    }

                    return result;
                }

                continue;
            }

            if (
                c == ' ' ||
                c == '\t' ||
                c == '\r' ||
                c == '\n'
            ) {
                if (!result.empty()) {
                    return result;
                }

                continue;
            }

            if (result.size() >= 64) {
                throw std::runtime_error(
                    "PBM token too long"
                );
            }

            result.push_back(c);
        }

        if (input.bad()) {
            throw std::runtime_error(
                "PBM read failed"
            );
        }

        return result;
    };

    if (next_token() != "P1") {
        throw std::runtime_error(
            "Only ASCII PBM P1 is supported"
        );
    }

    const Integer width = parse_integer(next_token());
    const Integer height = parse_integer(next_token());

    if (
        width <= 0 ||
        height <= 0 ||
        width > 4096 ||
        height > 4096
    ) {
        throw std::runtime_error(
            "Invalid PBM dimensions"
        );
    }

    constexpr Integer MAX_PIXELS = 4000000;

    if (width * height > MAX_PIXELS) {
        throw std::runtime_error(
            "PBM pixel budget exceeded"
        );
    }

    Values rows;
    rows.reserve(static_cast<std::size_t>(height));

    for (Integer y = 0; y < height; ++y) {
        Integer black_pixels = 0;

        for (Integer x = 0; x < width; ++x) {
            token = next_token();

            if (token == "1") {
                ++black_pixels;
            } else if (token != "0") {
                throw std::runtime_error(
                    "PBM pixel must be 0 or 1"
                );
            }
        }

        rows.push_back(black_pixels);
    }

    if (!next_token().empty()) {
        throw std::runtime_error(
            "Unexpected trailing PBM data"
        );
    }

    validate_values(rows);

    return rows;
}

Values load_pbm(const std::string& path) {
    std::ifstream input(path);

    if (!input) {
        throw std::runtime_error(
            "Cannot open PBM image"
        );
    }

    return parse_pbm(input);
}

Values parse_payload(const std::string& value) {
    const std::string text = trim(value);

    if (text.starts_with("P1:")) {
        std::istringstream image(
            "P1 " + text.substr(3)
        );

        return parse_pbm(image);
    }

    return parse_numbers(text);
}

// The input constraints guarantee that all six
// operations below fit into signed 64-bit integers.
//
// Maximum square sum:
// 65536 * 1,000,000^2
// = 65,536,000,000,000,000
// < INT64_MAX.

Integer execute(
    Expert expert,
    const Values& values
) {
    validate_values(values);

    switch (expert) {
        case Expert::Sum: {
            Integer result = 0;

            for (Integer value : values) {
                result += value;
            }

            return result;
        }

        case Expert::Min: {
            return *std::min_element(
                values.begin(),
                values.end()
            );
        }

        case Expert::Max: {
            return *std::max_element(
                values.begin(),
                values.end()
            );
        }

        case Expert::Count: {
            return static_cast<Integer>(
                values.size()
            );
        }

        case Expert::Range: {
            const auto bounds =
                std::minmax_element(
                    values.begin(),
                    values.end()
                );

            return *bounds.second - *bounds.first;
        }

        case Expert::SquareSum: {
            Integer result = 0;

            for (Integer value : values) {
                result += value * value;
            }

            return result;
        }
    }

    throw std::runtime_error("Unknown expert");
}

std::size_t expert_id(const std::string& name) {
    for (
        std::size_t i = 0;
        i < EXPERT_COUNT;
        ++i
    ) {
        if (EXPERT_NAMES[i] == name) {
            return i;
        }
    }

    throw std::runtime_error(
        "Unknown expert name: " + name
    );
}

struct Example {
    std::string instruction;
    Values values;
    Integer expected = 0;
};

std::vector<Example> load_examples(
    const std::string& path
) {
    std::ifstream input(path);

    if (!input) {
        throw std::runtime_error(
            "Cannot open challenge dataset"
        );
    }

    std::vector<Example> result;

    std::string line;
    std::size_t total_bytes = 0;

    while (read_bounded_line(input, line)) {
        total_bytes += line.size() + 1;

        if (total_bytes > MAX_DATA_BYTES) {
            throw std::runtime_error(
                "Challenge dataset too large"
            );
        }

        line = trim(line);

        if (line.empty() || line.front() == '#') {
            continue;
        }

        if (result.size() >= MAX_EXAMPLES) {
            throw std::runtime_error(
                "Too many examples"
            );
        }

        const auto first = line.find('|');

        if (first == std::string::npos) {
            throw std::runtime_error(
                "Missing first separator"
            );
        }

        const auto second =
            line.find('|', first + 1);

        if (
            second == std::string::npos ||
            line.find('|', second + 1)
                != std::string::npos
        ) {
            throw std::runtime_error(
                "Invalid challenge format"
            );
        }

        Example example;

        example.instruction = trim(
            line.substr(0, first)
        );

        if (features(example.instruction).empty()) {
            throw std::runtime_error(
                "Instruction has no features"
            );
        }

        example.values = parse_payload(
            line.substr(
                first + 1,
                second - first - 1
            )
        );

        example.expected = parse_integer(
            trim(line.substr(second + 1))
        );

        result.push_back(std::move(example));
    }

    if (result.empty()) {
        throw std::runtime_error(
            "No challenge examples"
        );
    }

    return result;
}

// Induce an expert from input-output examples.
// No expert label is supplied by the dataset.

std::size_t induce_expert(
    const std::vector<const Example*>& group
) {
    if (group.size() < 2) {
        throw std::runtime_error(
            "At least two examples are required"
        );
    }

    std::set<Values> distinct_inputs;

    for (const Example* example : group) {
        distinct_inputs.insert(example->values);
    }

    if (distinct_inputs.size() < 2) {
        throw std::runtime_error(
            "Examples must contain distinct inputs"
        );
    }

    std::vector<std::size_t> candidates;

    for (
        std::size_t i = 0;
        i < EXPERT_COUNT;
        ++i
    ) {
        bool matches = true;

        for (const Example* example : group) {
            const Integer actual = execute(
                static_cast<Expert>(i),
                example->values
            );

            if (actual != example->expected) {
                matches = false;
                break;
            }
        }

        if (matches) {
            candidates.push_back(i);
        }
    }

    if (candidates.empty()) {
        throw std::runtime_error(
            "NO_MATCHING_EXPERT"
        );
    }

    if (candidates.size() != 1) {
        throw std::runtime_error(
            "AMBIGUOUS_CHALLENGE"
        );
    }

    return candidates.front();
}

struct RoutingDecision {
    bool known = false;
    std::size_t expert = 0;
    Integer margin = 0;
};

class Router {
public:
    using Storage = std::map<std::string, Weights>;

    Weights scores(
        const std::string& instruction
    ) const {
        Weights result{};

        for (const auto& token : features(instruction)) {
            const auto it = weights_.find(token);

            if (it == weights_.end()) {
                continue;
            }

            for (
                std::size_t i = 0;
                i < EXPERT_COUNT;
                ++i
            ) {
                result[i] += it->second[i];
            }
        }

        return result;
    }

    RoutingDecision predict(
        const std::string& instruction
    ) const {
        const auto tokens = features(instruction);

        for (const auto& token : tokens) {
            if (
                token == "jangan" ||
                token == "bukan" ||
                token == "tidak" ||
                token == "not"
            ) {
                return RoutingDecision{};
            }
        }

        std::optional<std::size_t> chosen;

        for (const auto& token : tokens) {
            const auto it = weights_.find(token);

            if (it == weights_.end()) {
                continue;
            }

            std::size_t top = 0;

            for (
                std::size_t i = 1;
                i < EXPERT_COUNT;
                ++i
            ) {
                if (it->second[i] > it->second[top]) {
                    top = i;
                }
            }

            if (it->second[top] <= 0) {
                continue;
            }

            std::size_t ties = 0;

            for (
                std::size_t i = 0;
                i < EXPERT_COUNT;
                ++i
            ) {
                if (it->second[i] == it->second[top]) {
                    ++ties;
                }
            }

            if (ties != 1) {
                continue;
            }

            if (chosen && *chosen != top) {
                return RoutingDecision{};
            }

            chosen = top;
        }

        const Weights current = scores(instruction);

        std::size_t best = 0;

        for (
            std::size_t i = 1;
            i < EXPERT_COUNT;
            ++i
        ) {
            if (current[i] > current[best]) {
                best = i;
            }
        }

        Integer second =
            std::numeric_limits<Integer>::min();

        for (
            std::size_t i = 0;
            i < EXPERT_COUNT;
            ++i
        ) {
            if (i != best) {
                second = std::max(second, current[i]);
            }
        }

        RoutingDecision decision;

        decision.expert = best;
        decision.margin = current[best] - second;

        decision.known =
            current[best] > 0 &&
            decision.margin > 0;

        return decision;
    }

    bool learn(
        const std::string& instruction,
        std::size_t target
    ) {
        if (target >= EXPERT_COUNT) {
            throw std::runtime_error(
                "Invalid training target"
            );
        }

        const auto tokens = features(instruction);

        if (tokens.empty()) {
            throw std::runtime_error(
                "Training instruction is empty"
            );
        }

        const Weights current = scores(instruction);

        std::size_t competitor =
            target == 0 ? 1 : 0;

        for (
            std::size_t i = 0;
            i < EXPERT_COUNT;
            ++i
        ) {
            if (
                i != target &&
                current[i] > current[competitor]
            ) {
                competitor = i;
            }
        }

        if (
            current[target] > 0 &&
            current[target] >=
                current[competitor] + 1
        ) {
            return false;
        }

        // Multiclass perceptron update.

        for (const auto& token : tokens) {
            if (
                !weights_.contains(token) &&
                weights_.size() >= MAX_FEATURES
            ) {
                throw std::runtime_error(
                    "Feature budget exceeded"
                );
            }

            auto& row = weights_[token];

            if (
                row[target] >= MAX_WEIGHT ||
                row[competitor] <= -MAX_WEIGHT
            ) {
                throw std::runtime_error(
                    "Weight range exceeded"
                );
            }

            ++row[target];
            --row[competitor];
        }

        return true;
    }

    void train(
        const std::vector<Example>& examples
    ) {
        std::map<
            std::string,
            std::vector<const Example*>
        > groups;

        for (const auto& example : examples) {
            groups[example.instruction].push_back(
                &example
            );
        }

        std::map<std::string, std::size_t> targets;

        for (const auto& [instruction, group] : groups) {
            const std::size_t target =
                induce_expert(group);

            targets[instruction] = target;

            std::cout
                << "DISCOVERED "
                << instruction
                << " -> "
                << EXPERT_NAMES[target]
                << '\n';
        }

        constexpr std::size_t MAX_EPOCHS = 128;

        for (
            std::size_t epoch = 0;
            epoch < MAX_EPOCHS;
            ++epoch
        ) {
            std::size_t updates = 0;

            for (
                const auto& [instruction, target]
                : targets
            ) {
                if (learn(instruction, target)) {
                    ++updates;
                }
            }

            if (updates == 0) {
                for (
                    const auto& [instruction, target]
                    : targets
                ) {
                    const auto decision =
                        predict(instruction);

                    if (
                        !decision.known ||
                        decision.expert != target
                    ) {
                        throw std::runtime_error(
                            "Training consistency failure"
                        );
                    }
                }

                std::cout
                    << "TRAINING_CONVERGED "
                    << epoch + 1
                    << " epochs\n";

                return;
            }
        }

        throw std::runtime_error(
            "Router did not converge within epoch budget"
        );
    }

    void save(const std::string& path) const {
        if (weights_.empty()) {
            throw std::runtime_error(
                "Cannot save empty router"
            );
        }

        // Refuse ordinary overwrite of an existing
        // readable candidate artifact.
        {
            std::ifstream existing(path);

            if (existing.good()) {
                throw std::runtime_error(
                    "Output already exists; use a new path"
                );
            }
        }

        std::ofstream out(
            path,
            std::ios::out | std::ios::trunc | std::ios::binary
        );

        if (!out) {
            throw std::runtime_error(
                "Cannot create RBN model"
            );
        }

        out << "RB1_ROUTER_LAB_V1\n";

        for (const auto& [token, row] : weights_) {
            for (
                std::size_t i = 0;
                i < EXPERT_COUNT;
                ++i
            ) {
                if (row[i] != 0) {
                    out
                        << token
                        << ' '
                        << EXPERT_NAMES[i]
                        << ' '
                        << row[i]
                        << '\n';
                }
            }
        }

        out << "END_RB1\n";

        out.flush();

        if (!out) {
            throw std::runtime_error(
                "RBN write failed"
            );
        }

        out.close();

        if (!out) {
            throw std::runtime_error(
                "RBN close failed"
            );
        }
    }

    void save_packed(const std::string& path) const {
        if (weights_.empty()) {
            throw std::runtime_error(
                "Cannot save empty router"
            );
        }

        {
            std::ifstream existing(path);

            if (existing.good()) {
                throw std::runtime_error(
                    "Output already exists; use a new path"
                );
            }
        }

        for (const auto& [token, row] : weights_) {
            (void)token;

            std::size_t positives = 0;
            std::size_t negatives = 0;

            for (
                std::size_t i = 0;
                i < EXPERT_COUNT;
                ++i
            ) {
                if (row[i] == 1) {
                    ++positives;
                } else if (row[i] == -1) {
                    ++negatives;
                } else if (row[i] != 0) {
                    throw std::runtime_error(
                        "Model is not 1-bit packable"
                    );
                }
            }

            if (positives > 1 || negatives > 1) {
                throw std::runtime_error(
                    "Model is not 1-bit packable"
                );
            }
        }

        std::ofstream out(
            path,
            std::ios::out | std::ios::trunc | std::ios::binary
        );

        if (!out) {
            throw std::runtime_error(
                "Cannot create RB1W1 model"
            );
        }

        out.write("RB1W1", 5);

        const std::uint16_t count =
            static_cast<std::uint16_t>(weights_.size());

        const unsigned char header[3] = {
            static_cast<unsigned char>(count & 0xFF),
            static_cast<unsigned char>((count >> 8) & 0xFF),
            static_cast<unsigned char>(EXPERT_COUNT)
        };

        out.write(
            reinterpret_cast<const char*>(header),
            3
        );

        for (const auto& [token, row] : weights_) {
            if (token.size() > 255) {
                throw std::runtime_error(
                    "Token too long for RB1W1"
                );
            }

            std::size_t positive = 7;
            std::size_t negative = 7;

            for (
                std::size_t i = 0;
                i < EXPERT_COUNT;
                ++i
            ) {
                if (row[i] == 1) {
                    positive = i;
                } else if (row[i] == -1) {
                    negative = i;
                }
            }

            const unsigned char length =
                static_cast<unsigned char>(token.size());

            const unsigned char code =
                static_cast<unsigned char>(
                    positive | (negative << 3)
                );

            out.put(static_cast<char>(length));
            out.write(
                token.data(),
                static_cast<std::streamsize>(token.size())
            );
            out.put(static_cast<char>(code));
        }

        out.flush();

        if (!out) {
            throw std::runtime_error(
                "RB1W1 write failed"
            );
        }

        out.close();

        if (!out) {
            throw std::runtime_error(
                "RB1W1 close failed"
            );
        }
    }

    static Router load_packed(std::istream& input) {
        const std::uint16_t count = read_u16_le(input);
        const unsigned char experts = read_u8(input);

        if (experts != EXPERT_COUNT) {
            throw std::runtime_error(
                "Unsupported RB1W1 expert count"
            );
        }

        if (count == 0 || count > MAX_FEATURES) {
            throw std::runtime_error(
                "Invalid RB1W1 feature count"
            );
        }

        Router router;
        router.profile_ = "RB1W1";

        for (std::size_t f = 0; f < count; ++f) {
            const unsigned char length = read_u8(input);

            if (length == 0 || length > MAX_INSTRUCTION) {
                throw std::runtime_error(
                    "Invalid RB1W1 token length"
                );
            }

            std::string token(length, '\0');

            input.read(
                token.data(),
                static_cast<std::streamsize>(length)
            );

            if (
                input.gcount() !=
                static_cast<std::streamsize>(length)
            ) {
                throw std::runtime_error(
                    "Truncated RB1W1 token"
                );
            }

            const unsigned char code = read_u8(input);
            const std::size_t positive = code & 7;
            const std::size_t negative = (code >> 3) & 7;

            if (
                positive >= EXPERT_COUNT &&
                positive != 7
            ) {
                throw std::runtime_error(
                    "Invalid RB1W1 positive expert"
                );
            }

            if (
                negative >= EXPERT_COUNT &&
                negative != 7
            ) {
                throw std::runtime_error(
                    "Invalid RB1W1 negative expert"
                );
            }

            if (
                positive == negative &&
                positive < EXPERT_COUNT
            ) {
                throw std::runtime_error(
                    "Invalid RB1W1 code"
                );
            }

            const auto parsed = features(token);

            if (
                parsed.size() != 1 ||
                *parsed.begin() != token
            ) {
                throw std::runtime_error(
                    "Invalid RB1W1 feature"
                );
            }

            if (router.weights_.contains(token)) {
                throw std::runtime_error(
                    "Duplicate RB1W1 feature"
                );
            }

            Weights row{};

            if (positive < EXPERT_COUNT) {
                row[positive] = 1;
            }

            if (negative < EXPERT_COUNT) {
                row[negative] = -1;
            }

            router.weights_[token] = row;
        }

        if (input.peek() != std::char_traits<char>::eof()) {
            throw std::runtime_error(
                "Unexpected trailing RB1W1 data"
            );
        }

        if (input.bad()) {
            throw std::runtime_error(
                "RB1W1 read failed"
            );
        }

        return router;
    }

    static Router load(const std::string& path) {
        std::ifstream input(path, std::ios::binary);

        if (!input) {
            throw std::runtime_error(
                "Cannot open RBN model"
            );
        }

        char magic[5] = {};

        input.read(magic, 5);

        const bool packed =
            input.gcount() == 5 &&
            std::string_view(magic, 5) == "RB1W1";

        input.clear();
        input.seekg(0);

        if (packed) {
            input.read(magic, 5);

            return load_packed(input);
        }

        std::string line;

        if (
            !read_bounded_line(input, line) ||
            trim(line) != "RB1_ROUTER_LAB_V1"
        ) {
            throw std::runtime_error(
                "Unsupported RBN profile"
            );
        }

        Router router;
        bool completed = false;

        std::size_t total_bytes = 0;

        while (read_bounded_line(input, line)) {
            total_bytes += line.size() + 1;

            if (total_bytes > MAX_DATA_BYTES) {
                throw std::runtime_error(
                    "RBN model too large"
                );
            }

            line = trim(line);

            if (line == "END_RB1") {
                completed = true;
                break;
            }

            std::istringstream record(line);

            std::string token;
            std::string expert;
            std::string value_text;
            std::string extra;

            if (
                !(record >> token >> expert >> value_text) ||
                (record >> extra)
            ) {
                throw std::runtime_error(
                    "Invalid RBN record"
                );
            }

            const auto parsed_features =
                features(token);

            if (
                parsed_features.size() != 1 ||
                *parsed_features.begin() != token
            ) {
                throw std::runtime_error(
                    "Invalid RBN feature"
                );
            }

            const Integer value =
                parse_integer(value_text);

            if (
                value == 0 ||
                value < -MAX_WEIGHT ||
                value > MAX_WEIGHT
            ) {
                throw std::runtime_error(
                    "Invalid RBN weight"
                );
            }

            if (
                !router.weights_.contains(token) &&
                router.weights_.size() >= MAX_FEATURES
            ) {
                throw std::runtime_error(
                    "RBN feature budget exceeded"
                );
            }

            const auto id = expert_id(expert);

            auto& row = router.weights_[token];

            if (row[id] != 0) {
                throw std::runtime_error(
                    "Duplicate RBN weight"
                );
            }

            row[id] = value;
        }

        if (!completed || router.weights_.empty()) {
            throw std::runtime_error(
                "Incomplete or empty RBN"
            );
        }

        if (input.peek() != std::char_traits<char>::eof()) {
            throw std::runtime_error(
                "Unexpected trailing RBN data"
            );
        }

        if (input.bad()) {
            throw std::runtime_error(
                "RBN read failed"
            );
        }

        return router;
    }

    std::size_t feature_count() const {
        return weights_.size();
    }

    std::size_t nonzero_weights() const {
        std::size_t result = 0;

        for (const auto& [token, row] : weights_) {
            (void)token;

            for (Integer weight : row) {
                if (weight != 0) {
                    ++result;
                }
            }
        }

        return result;
    }

    bool operator==(const Router& other) const {
        return weights_ == other.weights_;
    }

    const std::string& profile() const {
        return profile_;
    }

private:
    Storage weights_;
    std::string profile_ = "RB1_ROUTER_LAB_V1";
};

struct Evaluation {
    std::size_t total = 0;
    std::size_t correct = 0;
    std::size_t incorrect = 0;
    std::size_t unknown = 0;
};

Evaluation evaluate(
    const Router& router,
    const std::vector<Example>& examples
) {
    Evaluation result;

    for (const auto& example : examples) {
        ++result.total;

        const auto decision =
            router.predict(example.instruction);

        if (!decision.known) {
            ++result.unknown;
            continue;
        }

        const Integer actual = execute(
            static_cast<Expert>(decision.expert),
            example.values
        );

        if (actual == example.expected) {
            ++result.correct;
        } else {
            ++result.incorrect;
        }
    }

    return result;
}

void print_evaluation(const Evaluation& evaluation) {
    std::cout
        << "TOTAL=" << evaluation.total << '\n'
        << "CORRECT=" << evaluation.correct << '\n'
        << "INCORRECT=" << evaluation.incorrect << '\n'
        << "UNKNOWN=" << evaluation.unknown << '\n';

    if (evaluation.total != 0) {
        const double accuracy =
            static_cast<double>(evaluation.correct) /
            static_cast<double>(evaluation.total);

        const double coverage =
            static_cast<double>(
                evaluation.total - evaluation.unknown
            ) /
            static_cast<double>(evaluation.total);

        std::cout
            << "ACCURACY=" << accuracy << '\n'
            << "COVERAGE=" << coverage << '\n';
    }
}

void validate_holdout(
    const std::vector<Example>& training,
    const std::vector<Example>& validation
) {
    std::set<Values> training_inputs;

    for (const auto& example : training) {
        training_inputs.insert(example.values);
    }

    for (const auto& example : validation) {
        if (training_inputs.contains(example.values)) {
            throw std::runtime_error(
                "Validation input also exists in training"
            );
        }
    }
}

void infer(
    const Router& router,
    const std::string& instruction,
    const Values& values
) {
    const auto decision = router.predict(instruction);

    if (!decision.known) {
        std::cout << "UNKNOWN\n";
        return;
    }

    const Integer result = execute(
        static_cast<Expert>(decision.expert),
        values
    );

    std::cout
        << "EXPERT="
        << EXPERT_NAMES[decision.expert]
        << " RESULT="
        << result
        << " ROUTER_MARGIN="
        << decision.margin
        << '\n';
}

void require(bool condition, const std::string& message) {
    if (!condition) {
        throw std::runtime_error(
            "SELFTEST FAILED: " + message
        );
    }
}

void selftest() {
    const Values values = {2, 3, 4};

    require(
        execute(Expert::Sum, values) == 9,
        "SUM"
    );

    require(
        execute(Expert::Min, values) == 2,
        "MIN"
    );

    require(
        execute(Expert::Max, values) == 4,
        "MAX"
    );

    require(
        execute(Expert::Count, values) == 3,
        "COUNT"
    );

    require(
        execute(Expert::Range, values) == 2,
        "RANGE"
    );

    require(
        execute(Expert::SquareSum, values) == 29,
        "SQUARE_SUM"
    );

    const Values negative = {-5, 2, 8};

    require(
        execute(Expert::Sum, negative) == 5,
        "Negative summation"
    );

    require(
        execute(Expert::Range, negative) == 13,
        "Negative range"
    );

    std::istringstream image(
        "P1\n"
        "3 3\n"
        "1 1 0\n"
        "1 1 1\n"
        "1 0 0\n"
    );

    const auto rows = parse_pbm(image);

    require(
        rows == Values({2, 3, 1}),
        "PBM row encoding"
    );

    require(
        execute(Expert::Sum, rows) == 6,
        "PBM black pixel count"
    );

    bool rejected = false;

    try {
        (void)parse_numbers("1000001");
    } catch (const std::exception&) {
        rejected = true;
    }

    require(rejected, "Input bounds");

    std::vector<Example> training = {
        {"jumlahkan", {2, 3, 4}, 9},
        {"jumlahkan", {7, 8}, 15},
        {"terbesar", {5, 7, 2}, 7},
        {"terbesar", {3, 8, 1}, 8}
    };

    Router router;
    router.train(training);

    const auto sum_decision =
        router.predict("tolong jumlahkan");

    require(
        sum_decision.known &&
        sum_decision.expert ==
            static_cast<std::size_t>(Expert::Sum),
        "Learned SUM routing"
    );

    const auto max_decision =
        router.predict("terbesar");

    require(
        max_decision.known &&
        max_decision.expert ==
            static_cast<std::size_t>(Expert::Max),
        "Learned MAX routing"
    );

    require(
        !router.predict("unrecognized").known,
        "Unknown rejection"
    );

    std::vector<Example> ambiguous = {
        {"ambiguous", {2, 2}, 2},
        {"ambiguous", {3, 3, 3}, 3}
    };

    rejected = false;

    try {
        Router candidate;
        candidate.train(ambiguous);
    } catch (const std::exception&) {
        rejected = true;
    }

    require(rejected, "Ambiguous challenges");

    std::cout << "SELFTEST PASS\n";
}

void usage() {
    std::cout
        << "Red Bean 1 v0.1.0 — THE SEED\n\n"

        << "Commands:\n"

        << "  rb1 version\n"

        << "  rb1 selftest\n"

        << "  rb1 train <train.txt> "
        << "<validation.txt> <candidate.rbn>\n"

        << "  rb1 upgrade <base.rbn> "
        << "<train.txt> <validation.txt> "
        << "<candidate.rbn>\n"

        << "  rb1 ask <model.rbn> "
        << "<instruction> <numbers>\n"

        << "  rb1 image <model.rbn> "
        << "<instruction> <image.pbm>\n"

        << "  rb1 stream <model.rbn>\n"

        << "  rb1 eval <model.rbn> <dataset.txt>\n"

        << "  rb1 inspect <model.rbn>\n"

        << "  rb1 pack <in.rbn> <out.rbn1>\n"

        << "  rb1 unpack <in.rbn1> <out.rbn>\n"

        << "  rb1 core <EXPERT> <numbers>\n";
}

} // namespace rb1

int main(int argc, char** argv) {
    using namespace rb1;

    try {
        if (argc < 2) {
            usage();
            return 0;
        }

        const std::string command = argv[1];

        if (command == "version" && argc == 2) {
            std::cout
                << "Red Bean 1 v0.1.0\n"
                << "Profiles: RB1_ROUTER_LAB_V1, RB1W1\n"
                << "Runtime: C++20 CPU\n"
                << "Experts: 6\n";

            return 0;
        }

        if (command == "selftest" && argc == 2) {
            selftest();
            return 0;
        }

        if (
            (command == "train" && argc == 5) ||
            (command == "upgrade" && argc == 6)
        ) {
            const bool upgrading =
                command == "upgrade";

            const int offset = upgrading ? 1 : 0;

            const auto training =
                load_examples(argv[2 + offset]);

            const auto validation =
                load_examples(argv[3 + offset]);

            validate_holdout(training, validation);

            Router candidate = upgrading
                ? Router::load(argv[2])
                : Router{};

            if (upgrading) {
                std::cout << "BASELINE_EVALUATION\n";

                print_evaluation(
                    evaluate(candidate, validation)
                );
            }

            candidate.train(training);

            const auto evaluation =
                evaluate(candidate, validation);

            std::cout << "CANDIDATE_EVALUATION\n";

            print_evaluation(evaluation);

            if (evaluation.correct != evaluation.total) {
                std::cerr
                    << "CANDIDATE_REJECTED\n";

                return 2;
            }

            const std::string output =
                argv[4 + offset];

            candidate.save(output);

            const auto reloaded = Router::load(output);

            if (!(candidate == reloaded)) {
                throw std::runtime_error(
                    "Saved model failed round-trip"
                );
            }

            std::cout
                << "CANDIDATE_SAVED=" << output << '\n'
                << "FEATURES="
                << candidate.feature_count() << '\n'
                << "NONZERO_WEIGHTS="
                << candidate.nonzero_weights() << '\n';

            return 0;
        }

        if (command == "ask" && argc == 5) {
            const auto router = Router::load(argv[2]);

            infer(
                router,
                argv[3],
                parse_numbers(argv[4])
            );

            return 0;
        }

        if (command == "image" && argc == 5) {
            const auto router = Router::load(argv[2]);

            infer(
                router,
                argv[3],
                load_pbm(argv[4])
            );

            return 0;
        }

        if (command == "stream" && argc == 3) {
            const auto router = Router::load(argv[2]);

            std::string line;

            while (read_bounded_line(std::cin, line)) {
                try {
                    const auto separator = line.find('|');

                    if (separator == std::string::npos) {
                        std::cout
                            << "ERROR=INVALID_REQUEST\n";

                        continue;
                    }

                    const auto instruction =
                        trim(line.substr(0, separator));

                    const auto payload =
                        trim(line.substr(separator + 1));

                    infer(
                        router,
                        instruction,
                        parse_payload(payload)
                    );
                } catch (const std::exception& error) {
                    std::cout
                        << "ERROR="
                        << error.what()
                        << '\n';
                }

                std::cout.flush();
            }

            return 0;
        }

        if (command == "eval" && argc == 4) {
            const auto router = Router::load(argv[2]);
            const auto dataset = load_examples(argv[3]);

            const auto result =
                evaluate(router, dataset);

            print_evaluation(result);

            return result.correct == result.total
                ? 0
                : 2;
        }

        if (command == "inspect" && argc == 3) {
            const auto router = Router::load(argv[2]);

            std::cout
                << "PROFILE="
                << router.profile() << '\n'
                << "FEATURES="
                << router.feature_count() << '\n'
                << "NONZERO_WEIGHTS="
                << router.nonzero_weights() << '\n';

            return 0;
        }

        if (command == "pack" && argc == 4) {
            const auto router = Router::load(argv[2]);

            router.save_packed(argv[3]);

            std::cout
                << "PACKED=" << argv[3] << '\n'
                << "PROFILE=RB1W1\n";

            return 0;
        }

        if (command == "unpack" && argc == 4) {
            const auto router = Router::load(argv[2]);

            router.save(argv[3]);

            std::cout
                << "UNPACKED=" << argv[3] << '\n'
                << "PROFILE=RB1_ROUTER_LAB_V1\n";

            return 0;
        }

        if (command == "core" && argc == 4) {
            const auto expert = expert_id(argv[2]);

            const auto values = parse_numbers(argv[3]);

            std::cout
                << execute(
                    static_cast<Expert>(expert),
                    values
                )
                << '\n';

            return 0;
        }

        usage();
        return 1;

    } catch (const std::exception& error) {
        std::cerr
            << "RB1 ERROR: "
            << error.what()
            << '\n';

        return 1;
    }
}
