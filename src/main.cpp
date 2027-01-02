// Red Bean 1 — The Seed
// Version 0.15.0
// Copyright (c) 2026 Muhammad_Afgan.
//
// Experimental sparse expert routing system.
// C++20 standard library only.

#include <algorithm>
#include <array>
#include <atomic>
#include <bit>
#include <charconv>
#include <chrono>
#include <cctype>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <filesystem>
#include <iomanip>
#include <iostream>
#include <limits>
#include <map>
#include <optional>
#include <set>
#include <sstream>
#include <stdexcept>
#include <string>
#include <string_view>
#include <unordered_map>
#include <utility>
#include <vector>

#if !defined(_WIN32)
#include <arpa/inet.h>
#include <cerrno>
#include <csignal>
#include <netinet/in.h>
#include <signal.h>
#include <sys/socket.h>
#include <sys/time.h>
#include <unistd.h>
#endif

#ifndef RB1_VERSION
#define RB1_VERSION "0.15.0"
#endif

namespace rb1 {

using Integer = std::int64_t;
using Values = std::vector<Integer>;

constexpr std::size_t MAX_VALUES = 65536;
constexpr std::size_t MAX_INSTRUCTION = 512;
constexpr std::size_t MAX_FEATURES = 16384;
constexpr std::size_t MAX_EXAMPLES = 10000;
constexpr std::size_t MAX_LINE = 1024 * 1024;
constexpr std::size_t MAX_DATA_BYTES = 32 * 1024 * 1024;

constexpr Integer MAX_ABS_VALUE = 1000000000000;
constexpr Integer MAX_WEIGHT = 1000000;
constexpr int MAX_DECIMALS = 6;

constexpr std::size_t EXPERT_COUNT = 15;

constexpr std::array<std::string_view, EXPERT_COUNT>
EXPERT_NAMES = {
    "SUM",
    "MIN",
    "MAX",
    "COUNT",
    "RANGE",
    "SQUARE_SUM",
    "PRODUCT",
    "MEAN",
    "MEDIAN",
    "GCD",
    "LCM",
    "MODE",
    "DIFF",
    "PERCENT",
    "RANK"
};

using Weights = std::array<Integer, EXPERT_COUNT>;

enum class Expert : std::size_t {
    Sum = 0,
    Min = 1,
    Max = 2,
    Count = 3,
    Range = 4,
    SquareSum = 5,
    Product = 6,
    Mean = 7,
    Median = 8,
    Gcd = 9,
    Lcm = 10,
    Mode = 11,
    Diff = 12,
    Percent = 13,
    Rank = 14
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

Integer pow10_integer(int decimals) {
    Integer result = 1;

    for (int i = 0; i < decimals; ++i) {
        result *= 10;
    }

    return result;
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

using Sha256Digest = std::array<std::uint8_t, 32>;

class Sha256 {
public:
    Sha256()
        : h_{
              0x6a09e667U, 0xbb67ae85U, 0x3c6ef372U, 0xa54ff53aU,
              0x510e527fU, 0x9b05688cU, 0x1f83d9abU, 0x5be0cd19U
          } {}

    void update(const std::uint8_t* data, std::size_t len) {
        total_len_ += len;

        while (len > 0) {
            const std::size_t take =
                std::min<std::size_t>(64 - buffer_len_, len);

            std::memcpy(
                buffer_.data() + buffer_len_,
                data,
                take
            );

            buffer_len_ += take;
            data += take;
            len -= take;

            if (buffer_len_ == 64) {
                compress(buffer_.data());
                buffer_len_ = 0;
            }
        }
    }

    Sha256Digest final() {
        const std::uint64_t bits = total_len_ * 8;
        const std::uint8_t pad = 0x80;

        update(&pad, 1);

        const std::uint8_t zero = 0;

        while (buffer_len_ != 56) {
            update(&zero, 1);
        }

        std::array<std::uint8_t, 8> length_bytes{};

        for (int i = 0; i < 8; ++i) {
            length_bytes[static_cast<std::size_t>(i)] =
                static_cast<std::uint8_t>(
                    bits >> (56 - 8 * i)
                );
        }

        update(length_bytes.data(), length_bytes.size());

        Sha256Digest out{};

        for (std::size_t i = 0; i < 8; ++i) {
            out[i * 4] =
                static_cast<std::uint8_t>(h_[i] >> 24);
            out[i * 4 + 1] =
                static_cast<std::uint8_t>(h_[i] >> 16);
            out[i * 4 + 2] =
                static_cast<std::uint8_t>(h_[i] >> 8);
            out[i * 4 + 3] =
                static_cast<std::uint8_t>(h_[i]);
        }

        return out;
    }

private:
    static std::uint32_t rotr(
        std::uint32_t value,
        int shift
    ) {
        return (value >> shift) | (value << (32 - shift));
    }

    void compress(const std::uint8_t block[64]) {
        static constexpr std::array<std::uint32_t, 64> K = {
            0x428a2f98U, 0x71374491U, 0xb5c0fbcfU, 0xe9b5dba5U,
            0x3956c25bU, 0x59f111f1U, 0x923f82a4U, 0xab1c5ed5U,
            0xd807aa98U, 0x12835b01U, 0x243185beU, 0x550c7dc3U,
            0x72be5d74U, 0x80deb1feU, 0x9bdc06a7U, 0xc19bf174U,
            0xe49b69c1U, 0xefbe4786U, 0x0fc19dc6U, 0x240ca1ccU,
            0x2de92c6fU, 0x4a7484aaU, 0x5cb0a9dcU, 0x76f988daU,
            0x983e5152U, 0xa831c66dU, 0xb00327c8U, 0xbf597fc7U,
            0xc6e00bf3U, 0xd5a79147U, 0x06ca6351U, 0x14292967U,
            0x27b70a85U, 0x2e1b2138U, 0x4d2c6dfcU, 0x53380d13U,
            0x650a7354U, 0x766a0abbU, 0x81c2c92eU, 0x92722c85U,
            0xa2bfe8a1U, 0xa81a664bU, 0xc24b8b70U, 0xc76c51a3U,
            0xd192e819U, 0xd6990624U, 0xf40e3585U, 0x106aa070U,
            0x19a4c116U, 0x1e376c08U, 0x2748774cU, 0x34b0bcb5U,
            0x391c0cb3U, 0x4ed8aa4aU, 0x5b9cca4fU, 0x682e6ff3U,
            0x748f82eeU, 0x78a5636fU, 0x84c87814U, 0x8cc70208U,
            0x90befffaU, 0xa4506cebU, 0xbef9a3f7U, 0xc67178f2U
        };

        std::array<std::uint32_t, 64> w{};

        for (std::size_t i = 0; i < 16; ++i) {
            w[i] =
                (static_cast<std::uint32_t>(block[i * 4]) << 24) |
                (static_cast<std::uint32_t>(block[i * 4 + 1]) << 16) |
                (static_cast<std::uint32_t>(block[i * 4 + 2]) << 8) |
                static_cast<std::uint32_t>(block[i * 4 + 3]);
        }

        for (std::size_t i = 16; i < 64; ++i) {
            const std::uint32_t s0 =
                rotr(w[i - 15], 7) ^
                rotr(w[i - 15], 18) ^
                (w[i - 15] >> 3);
            const std::uint32_t s1 =
                rotr(w[i - 2], 17) ^
                rotr(w[i - 2], 19) ^
                (w[i - 2] >> 10);

            w[i] = w[i - 16] + s0 + w[i - 7] + s1;
        }

        std::uint32_t a = h_[0];
        std::uint32_t b = h_[1];
        std::uint32_t c = h_[2];
        std::uint32_t d = h_[3];
        std::uint32_t e = h_[4];
        std::uint32_t f = h_[5];
        std::uint32_t g = h_[6];
        std::uint32_t h = h_[7];

        for (std::size_t i = 0; i < 64; ++i) {
            const std::uint32_t s1 =
                rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
            const std::uint32_t ch = (e & f) ^ (~e & g);
            const std::uint32_t t1 = h + s1 + ch + K[i] + w[i];
            const std::uint32_t s0 =
                rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
            const std::uint32_t maj =
                (a & b) ^ (a & c) ^ (b & c);
            const std::uint32_t t2 = s0 + maj;

            h = g;
            g = f;
            f = e;
            e = d + t1;
            d = c;
            c = b;
            b = a;
            a = t1 + t2;
        }

        h_[0] += a;
        h_[1] += b;
        h_[2] += c;
        h_[3] += d;
        h_[4] += e;
        h_[5] += f;
        h_[6] += g;
        h_[7] += h;
    }

    std::array<std::uint32_t, 8> h_{};
    std::array<std::uint8_t, 64> buffer_{};
    std::size_t buffer_len_ = 0;
    std::uint64_t total_len_ = 0;
};

Sha256Digest sha256(
    const std::uint8_t* data,
    std::size_t len
) {
    Sha256 hash;
    hash.update(data, len);
    return hash.final();
}

std::uint64_t crc64_xz(
    const std::uint8_t* data,
    std::size_t len
) {
    constexpr std::uint64_t polynomial =
        0xC96C5795D7870F42ULL;

    std::uint64_t crc = ~std::uint64_t{0};

    for (std::size_t i = 0; i < len; ++i) {
        crc ^= data[i];

        for (int bit = 0; bit < 8; ++bit) {
            crc = (crc >> 1) ^
                ((crc & 1ULL) != 0 ? polynomial : 0ULL);
        }
    }

    return ~crc;
}

std::string to_hex(const Sha256Digest& digest) {
    static constexpr char HEX[] = "0123456789abcdef";

    std::string out;
    out.reserve(digest.size() * 2);

    for (std::uint8_t byte : digest) {
        out.push_back(HEX[byte >> 4]);
        out.push_back(HEX[byte & 0x0F]);
    }

    return out;
}

std::uint16_t read_u16_le_bytes(
    const std::vector<std::uint8_t>& bytes,
    std::size_t& pos,
    const char* error
) {
    if (pos > bytes.size() || bytes.size() - pos < 2) {
        throw std::runtime_error(error);
    }

    const std::uint16_t value =
        static_cast<std::uint16_t>(bytes[pos]) |
        (static_cast<std::uint16_t>(bytes[pos + 1]) << 8);

    pos += 2;
    return value;
}

std::uint32_t read_u32_le_bytes(
    const std::vector<std::uint8_t>& bytes,
    std::size_t& pos,
    const char* error
) {
    if (pos > bytes.size() || bytes.size() - pos < 4) {
        throw std::runtime_error(error);
    }

    std::uint32_t value = 0;

    for (unsigned i = 0; i < 4; ++i) {
        value |=
            static_cast<std::uint32_t>(bytes[pos + i]) <<
            (8 * i);
    }

    pos += 4;
    return value;
}

std::uint64_t read_u64_le_bytes(
    const std::vector<std::uint8_t>& bytes,
    std::size_t& pos,
    const char* error
) {
    if (pos > bytes.size() || bytes.size() - pos < 8) {
        throw std::runtime_error(error);
    }

    std::uint64_t value = 0;

    for (unsigned i = 0; i < 8; ++i) {
        value |=
            static_cast<std::uint64_t>(bytes[pos + i]) <<
            (8 * i);
    }

    pos += 8;
    return value;
}

std::vector<std::uint8_t> read_file_bytes(
    const std::string& path,
    std::size_t max_bytes
) {
    std::ifstream input(path, std::ios::binary);

    if (!input) {
        throw std::runtime_error(
            "Cannot open RBN model"
        );
    }

    std::vector<std::uint8_t> bytes;
    std::array<char, 16384> buffer{};

    while (input) {
        input.read(
            buffer.data(),
            static_cast<std::streamsize>(buffer.size())
        );

        const std::streamsize count = input.gcount();

        if (count > 0) {
            const std::size_t chunk =
                static_cast<std::size_t>(count);

            if (chunk > max_bytes - bytes.size()) {
                throw std::runtime_error(
                    "RBN model too large"
                );
            }

            bytes.insert(
                bytes.end(),
                reinterpret_cast<const std::uint8_t*>(
                    buffer.data()
                ),
                reinterpret_cast<const std::uint8_t*>(
                    buffer.data()
                ) + chunk
            );
        }
    }

    if (input.bad()) {
        throw std::runtime_error(
            "RBN read failed"
        );
    }

    return bytes;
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

std::map<std::string, std::string> load_token_table(
    const char* path
) {
    std::map<std::string, std::string> table;
    std::ifstream input(path);

    if (!input) {
        return table;
    }

    std::string line;

    while (std::getline(input, line)) {
        const auto hash = line.find('#');

        if (hash != std::string::npos) {
            line = line.substr(0, hash);
        }

        const auto equals = line.find('=');

        if (equals == std::string::npos) {
            continue;
        }

        std::string key = trim(line.substr(0, equals));
        std::string value = trim(line.substr(equals + 1));

        const auto lower = [](unsigned char c) {
            return static_cast<char>(std::tolower(c));
        };

        std::transform(key.begin(), key.end(), key.begin(), lower);
        std::transform(value.begin(), value.end(), value.begin(), lower);

        if (!key.empty() && !value.empty()) {
            table[key] = value;
        }
    }

    return table;
}

const std::map<std::string, std::string>& alias_table() {
    static const std::map<std::string, std::string> table =
        load_token_table("data/aliases.txt");
    return table;
}

const std::map<std::string, std::string>& synonym_table() {
    static const std::map<std::string, std::string> table =
        load_token_table("data/synonyms.txt");
    return table;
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

struct ParsedInput {
    Values values;
    bool has_decimal = false;
};

bool is_number_token(const std::string& token) {
    if (token.empty()) {
        return false;
    }

    std::size_t pos = 0;

    if (token[pos] == '+' || token[pos] == '-') {
        ++pos;
    }

    if (pos >= token.size()) {
        return false;
    }

    bool digits = false;
    bool dot = false;

    for (; pos < token.size(); ++pos) {
        const char c = token[pos];

        if (c >= '0' && c <= '9') {
            digits = true;
            continue;
        }

        if (c == '.' && !dot) {
            dot = true;
            continue;
        }

        return false;
    }

    return digits;
}

ParsedInput parse_decimal_numbers(
    const std::string& text,
    int decimals
) {
    if (decimals < 0 || decimals > MAX_DECIMALS) {
        throw std::runtime_error(
            "Invalid decimals (0..6)"
        );
    }

    std::string normalized = text;

    for (char& c : normalized) {
        if (c == ',') {
            c = ' ';
        }
    }

    std::istringstream input(normalized);
    ParsedInput result;
    std::string token;
    const Integer scale = pow10_integer(decimals);

    while (input >> token) {
        if (result.values.size() >= MAX_VALUES) {
            throw std::runtime_error(
                "Numeric sequence too large"
            );
        }

        bool negative = false;
        std::size_t pos = 0;

        if (token[pos] == '+' || token[pos] == '-') {
            negative = token[pos] == '-';
            ++pos;
        }

        if (pos >= token.size()) {
            throw std::runtime_error(
                "Invalid number: " + token
            );
        }

        const std::size_t dot = token.find('.', pos);
        std::string int_part;
        std::string frac_part;

        if (dot == std::string::npos) {
            int_part = token.substr(pos);
        } else {
            if (token.find('.', dot + 1) != std::string::npos) {
                throw std::runtime_error(
                    "Invalid number: " + token
                );
            }

            int_part = token.substr(pos, dot - pos);
            frac_part = token.substr(dot + 1);

            if (frac_part.empty()) {
                throw std::runtime_error(
                    "Invalid number: " + token
                );
            }

            result.has_decimal = true;

            if (decimals == 0) {
                throw std::runtime_error(
                    "Decimal input requires --decimals N (1..6)"
                );
            }

            if (
                frac_part.size() >
                static_cast<std::size_t>(decimals)
            ) {
                throw std::runtime_error(
                    "Too many decimal digits (max " +
                    std::to_string(decimals) + ")"
                );
            }
        }

        if (int_part.empty() && frac_part.empty()) {
            throw std::runtime_error(
                "Invalid number: " + token
            );
        }

        for (char c : int_part) {
            if (c < '0' || c > '9') {
                throw std::runtime_error(
                    "Invalid number: " + token
                );
            }
        }

        for (char c : frac_part) {
            if (c < '0' || c > '9') {
                throw std::runtime_error(
                    "Invalid number: " + token
                );
            }
        }

        Integer whole = 0;

        if (!int_part.empty()) {
            const auto parsed = std::from_chars(
                int_part.data(),
                int_part.data() + int_part.size(),
                whole
            );

            if (
                parsed.ec != std::errc{} ||
                parsed.ptr != int_part.data() + int_part.size()
            ) {
                throw std::runtime_error(
                    "Invalid number: " + token
                );
            }
        }

        Integer frac = 0;

        for (char c : frac_part) {
            frac = frac * 10 + (c - '0');
        }

        for (
            std::size_t i = frac_part.size();
            i < static_cast<std::size_t>(decimals);
            ++i
        ) {
            frac *= 10;
        }

        if (whole > INT64_MAX / scale) {
            throw std::runtime_error(
                "Input value outside supported range"
            );
        }

        Integer scaled = whole * scale + frac;

        if (negative) {
            scaled = -scaled;
        }

        if (
            scaled < -MAX_ABS_VALUE ||
            scaled > MAX_ABS_VALUE
        ) {
            throw std::runtime_error(
                "Input value outside supported range"
            );
        }

        result.values.push_back(scaled);
    }

    if (result.values.empty()) {
        throw std::runtime_error(
            "Empty input sequence"
        );
    }

    return result;
}

ParsedInput parse_input_numbers(
    const std::string& text,
    int decimals
) {
    if (decimals < 0 || decimals > MAX_DECIMALS) {
        throw std::runtime_error(
            "Invalid decimals (0..6)"
        );
    }

    if (text.find('.') == std::string::npos) {
        ParsedInput result;
        result.values = parse_numbers(text);
        return result;
    }

    return parse_decimal_numbers(text, decimals);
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

struct ParsedPayload {
    bool image = false;
    Values values;
    Values image_rows;
};

ParsedPayload parse_payload_typed(
    const std::string& value,
    int decimals = 0,
    bool* has_decimal = nullptr
) {
    const std::string text = trim(value);
    ParsedPayload result;

    if (text.starts_with("P1:")) {
        std::istringstream image(
            "P1 " + text.substr(3)
        );

        result.values = parse_pbm(image);
        result.image_rows = result.values;
        result.image = true;

        if (has_decimal != nullptr) {
            *has_decimal = false;
        }

        return result;
    }

    const auto input = parse_input_numbers(text, decimals);

    result.values = input.values;

    if (has_decimal != nullptr) {
        *has_decimal = input.has_decimal;
    }

    return result;
}



// The input constraints guarantee that all six
// operations below fit into signed 64-bit integers.
//
// Maximum square sum:
// 65536 * 1,000,000^2
// = 65,536,000,000,000,000
// < INT64_MAX.

enum class RoundMode {
    HalfUp,
    HalfEven,
    Trunc
};

RoundMode parse_round_mode(const std::string& value) {
    if (value == "half-up") {
        return RoundMode::HalfUp;
    }

    if (value == "half-even") {
        return RoundMode::HalfEven;
    }

    if (value == "trunc") {
        return RoundMode::Trunc;
    }

    throw std::runtime_error(
        "Invalid round mode: " + value +
        " (expected half-up|half-even|trunc)"
    );
}

Integer round_div_integer(
    Integer numerator,
    Integer denominator,
    RoundMode mode = RoundMode::HalfUp
);

Integer execute(
    Expert expert,
    const Values& values,
    RoundMode mode = RoundMode::HalfUp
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
                if (value != 0) {
                    const Integer magnitude =
                        value < 0 ? -value : value;

                    if (magnitude > INT64_MAX / magnitude) {
                        throw std::runtime_error(
                            "Square sum overflow"
                        );
                    }

                    const Integer square = value * value;

                    if (result > INT64_MAX - square) {
                        throw std::runtime_error(
                            "Square sum overflow"
                        );
                    }

                    result += square;
                }
            }

            return result;
        }

        case Expert::Product: {
            Integer result = 1;

            for (Integer value : values) {
                if (value != 0) {
                    const Integer magnitude =
                        value < 0 ? -value : value;

                    if (
                        result > INT64_MAX / magnitude ||
                        result < -(INT64_MAX / magnitude)
                    ) {
                        throw std::runtime_error(
                            "Product overflow"
                        );
                    }
                }

                result *= value;
            }

            return result;
        }

        case Expert::Mean: {
            Integer result = 0;

            for (Integer value : values) {
                result += value;
            }

            return result /
                static_cast<Integer>(values.size());
        }

        case Expert::Median: {
            std::vector<Integer> sorted = values;

            std::sort(sorted.begin(), sorted.end());

            const std::size_t middle = sorted.size() / 2;

            if (sorted.size() % 2 == 1) {
                return sorted[middle];
            }

            return (sorted[middle - 1] + sorted[middle]) / 2;
        }

        case Expert::Gcd: {
            Integer result = 0;

            for (Integer value : values) {
                Integer current = value < 0 ? -value : value;

                while (current != 0) {
                    const Integer rest = result % current;
                    result = current;
                    current = rest;
                }
            }

            return result;
        }

        case Expert::Lcm: {
            Integer result = 1;

            for (Integer value : values) {
                const Integer current =
                    value < 0 ? -value : value;

                if (current == 0) {
                    return 0;
                }

                Integer a = result;
                Integer b = current;

                while (b != 0) {
                    const Integer rest = a % b;
                    a = b;
                    b = rest;
                }

                const Integer reduced = result / a;

                if (reduced > INT64_MAX / current) {
                    throw std::runtime_error(
                        "LCM overflow"
                    );
                }

                result = reduced * current;
            }

            return result;
        }

        case Expert::Mode: {
            std::map<Integer, std::size_t> counts;

            for (Integer value : values) {
                ++counts[value];
            }

            std::size_t best_count = 0;
            Integer best_value = 0;
            std::size_t winners = 0;

            for (const auto& [value, count] : counts) {
                if (count > best_count) {
                    best_count = count;
                    best_value = value;
                    winners = 1;
                } else if (count == best_count) {
                    ++winners;
                }
            }

            return winners == 1 ? best_value : 0;
        }

        case Expert::Diff: {
            if (values.size() < 2) {
                throw std::runtime_error(
                    "DIFF requires at least two values"
                );
            }

            return values[0] - values[1];
        }

        case Expert::Percent: {
            if (values.size() < 2) {
                throw std::runtime_error(
                    "PERCENT requires at least two values"
                );
            }

            if (values[1] == 0) {
                throw std::runtime_error(
                    "Division by zero"
                );
            }

            const Integer numerator = values[0] * 100;
            const Integer denominator = values[1];

            return round_div_integer(numerator, denominator, mode);
        }

        case Expert::Rank: {
            Integer rank = 0;

            for (Integer value : values) {
                if (value < values[0]) {
                    ++rank;
                }
            }

            return rank;
        }
    }

    throw std::runtime_error("Unknown expert");
}

Integer round_div_integer(
    Integer numerator,
    Integer denominator,
    RoundMode mode
) {
    if (denominator == 0) {
        throw std::runtime_error("Division by zero");
    }

    Integer quotient = numerator / denominator;
    const Integer remainder = numerator % denominator;

    if (remainder == 0 || mode == RoundMode::Trunc) {
        return quotient;
    }

    const Integer abs_remainder =
        remainder < 0 ? -remainder : remainder;
    const Integer abs_denominator =
        denominator < 0 ? -denominator : denominator;
    const Integer twice = abs_remainder * 2;
    bool round_away = twice > abs_denominator;

    if (!round_away && twice == abs_denominator) {
        round_away =
            mode == RoundMode::HalfUp || (quotient % 2 != 0);
    }

    if (round_away) {
        const bool negative =
            (numerator < 0) != (denominator < 0);

        quotient += negative ? -1 : 1;
    }

    return quotient;
}

Integer execute_scaled(
    Expert expert,
    const Values& values,
    int decimals,
    RoundMode mode = RoundMode::HalfUp
) {
    if (decimals < 0 || decimals > MAX_DECIMALS) {
        throw std::runtime_error(
            "Invalid decimals (0..6)"
        );
    }

    if (decimals == 0) {
        return execute(expert, values, mode);
    }

    validate_values(values);

    const Integer scale = pow10_integer(decimals);

    if (expert == Expert::Mean) {
        Integer sum = 0;

        for (Integer value : values) {
            sum += value;
        }

        const Integer count =
            static_cast<Integer>(values.size());
        const Integer quotient = sum / count;
        const Integer remainder = sum % count;

        if (
            quotient > INT64_MAX / scale ||
            quotient < INT64_MIN / scale
        ) {
            throw std::runtime_error(
                "Decimal formatting overflow"
            );
        }

        return quotient * scale +
            round_div_integer(remainder * scale, count, mode);
    }

    if (expert == Expert::Median) {
        std::vector<Integer> sorted = values;

        std::sort(sorted.begin(), sorted.end());

        const std::size_t middle = sorted.size() / 2;

        if (sorted.size() % 2 == 1) {
            const Integer value = sorted[middle];

            if (
                value > INT64_MAX / scale ||
                value < INT64_MIN / scale
            ) {
                throw std::runtime_error(
                    "Decimal formatting overflow"
                );
            }

            return value * scale;
        }

        const Integer sum =
            sorted[middle - 1] + sorted[middle];
        const Integer quotient = sum / 2;
        const Integer remainder = sum % 2;

        if (
            quotient > INT64_MAX / scale ||
            quotient < INT64_MIN / scale
        ) {
            throw std::runtime_error(
                "Decimal formatting overflow"
            );
        }

        return quotient * scale +
            round_div_integer(remainder * scale, 2, mode);
    }

    const Integer result = execute(expert, values, mode);

    if (
        result > INT64_MAX / scale ||
        result < INT64_MIN / scale
    ) {
        throw std::runtime_error(
            "Decimal formatting overflow"
        );
    }

    return result * scale;
}

std::string format_scaled_result(
    Integer scaled,
    int decimals
) {
    if (decimals == 0) {
        return std::to_string(scaled);
    }

    const bool negative = scaled < 0;
    const std::uint64_t magnitude = negative
        ? static_cast<std::uint64_t>(-(scaled + 1)) + 1
        : static_cast<std::uint64_t>(scaled);
    const std::uint64_t scale =
        static_cast<std::uint64_t>(pow10_integer(decimals));
    const std::uint64_t whole = magnitude / scale;
    const std::uint64_t fraction = magnitude % scale;

    std::ostringstream out;

    if (negative) {
        out << '-';
    }

    out
        << whole
        << '.'
        << std::setw(decimals)
        << std::setfill('0')
        << fraction;

    return out.str();
}

std::string format_result(
    Expert expert,
    const Values& values,
    int decimals
) {
    return format_scaled_result(
        execute_scaled(expert, values, decimals),
        decimals
    );
}

Integer execute_decimal_input(
    Expert expert,
    const Values& scaled_values,
    int decimals,
    RoundMode mode = RoundMode::HalfUp
) {
    if (decimals < 1 || decimals > MAX_DECIMALS) {
        throw std::runtime_error(
            "Invalid decimals (0..6)"
        );
    }

    validate_values(scaled_values);

    const Integer scale = pow10_integer(decimals);

    switch (expert) {
        case Expert::Count:
        case Expert::Percent:
        case Expert::Rank: {
            const Integer result =
                execute(expert, scaled_values, mode);

            if (
                result > INT64_MAX / scale ||
                result < INT64_MIN / scale
            ) {
                throw std::runtime_error(
                    "Decimal formatting overflow"
                );
            }

            return result * scale;
        }

        case Expert::Product:
        case Expert::SquareSum: {
            const Integer result =
                execute(expert, scaled_values, mode);

            return round_div_integer(result, scale, mode);
        }

        case Expert::Mean: {
            Integer sum = 0;

            for (Integer value : scaled_values) {
                sum += value;
            }

            return round_div_integer(
                sum,
                static_cast<Integer>(scaled_values.size()),
                mode
            );
        }

        case Expert::Median: {
            std::vector<Integer> sorted = scaled_values;

            std::sort(sorted.begin(), sorted.end());

            const std::size_t middle = sorted.size() / 2;

            if (sorted.size() % 2 == 1) {
                return sorted[middle];
            }

            return round_div_integer(
                sorted[middle - 1] + sorted[middle],
                2,
                mode
            );
        }

        default:
            return execute(expert, scaled_values, mode);
    }
}

Integer execute_input(
    Expert expert,
    const ParsedInput& input,
    int decimals,
    RoundMode mode = RoundMode::HalfUp
) {
    if (!input.has_decimal) {
        return execute_scaled(expert, input.values, decimals, mode);
    }

    return execute_decimal_input(
        expert,
        input.values,
        decimals,
        mode
    );
}

std::string format_input_result(
    Expert expert,
    const ParsedInput& input,
    int decimals,
    RoundMode mode = RoundMode::HalfUp
) {
    return format_scaled_result(
        execute_input(expert, input, decimals, mode),
        decimals
    );
}

std::string format_scaled_trimmed(
    Integer scaled,
    int decimals
) {
    std::string text = format_scaled_result(scaled, decimals);

    if (decimals > 0) {
        const auto dot = text.find('.');

        if (dot != std::string::npos) {
            while (!text.empty() && text.back() == '0') {
                text.pop_back();
            }

            if (!text.empty() && text.back() == '.') {
                text.pop_back();
            }
        }
    }

    return text;
}

std::string display_value(
    Integer value,
    int value_decimals
) {
    if (value_decimals == 0) {
        return std::to_string(value);
    }

    return format_scaled_trimmed(value, value_decimals);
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

struct ChallengeRecord {
    std::string instruction;
    std::set<std::string> tokens;
    bool image = false;
    Values values;
    Values image_rows;
    Integer expected = 0;
    std::optional<std::size_t> expert_label;
};

struct PromptRecord {
    std::string instruction;
    std::set<std::string> tokens;
    bool image = false;
    bool has_decimal = false;
    Values values;
    Values image_rows;
};

ChallengeRecord parse_challenge_line(
    const std::string& raw_line
) {
    const std::string line = trim(raw_line);
    const auto first = line.find('|');

    if (first == std::string::npos) {
        throw std::runtime_error(
            "Missing first separator"
        );
    }

    const auto second = line.find('|', first + 1);

    if (second == std::string::npos) {
        throw std::runtime_error(
            "Invalid challenge format"
        );
    }

    const auto third = line.find('|', second + 1);

    if (
        third != std::string::npos &&
        line.find('|', third + 1) != std::string::npos
    ) {
        throw std::runtime_error(
            "Invalid challenge format"
        );
    }

    ChallengeRecord record;

    record.instruction = trim(
        line.substr(0, first)
    );

    record.tokens = features(record.instruction);

    if (record.tokens.empty()) {
        throw std::runtime_error(
            "Instruction has no features"
        );
    }

    const auto payload = parse_payload_typed(
        line.substr(
            first + 1,
            second - first - 1
        )
    );

    record.image = payload.image;
    record.values = payload.values;
    record.image_rows = payload.image_rows;

    const std::string expected_text = third == std::string::npos
        ? line.substr(second + 1)
        : line.substr(
            second + 1,
            third - second - 1
        );

    record.expected = parse_integer(
        trim(expected_text)
    );

    if (third != std::string::npos) {
        std::string label = trim(
            line.substr(third + 1)
        );

        if (label.starts_with("EXPERT=")) {
            label = label.substr(7);
        }

        if (!label.empty()) {
            const std::size_t id = expert_id(label);

            if (
                execute(
                    static_cast<Expert>(id),
                    record.values
                ) != record.expected
            ) {
                throw std::runtime_error(
                    "Challenge label mismatch"
                );
            }

            record.expert_label = id;
        }
    }

    return record;
}

std::vector<ChallengeRecord> parse_challenge_block(
    std::istream& input
) {
    std::vector<ChallengeRecord> result;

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

        result.push_back(parse_challenge_line(line));
    }

    if (result.empty()) {
        throw std::runtime_error(
            "No challenge examples"
        );
    }

    return result;
}

std::vector<ChallengeRecord> load_challenge_records(
    const std::string& path
) {
    std::ifstream input(path);

    if (!input) {
        throw std::runtime_error(
            "Cannot open challenge dataset"
        );
    }

    return parse_challenge_block(input);
}

PromptRecord parse_prompt_line(
    const std::string& raw_line,
    int decimals = 0
) {
    const auto separator = raw_line.find('|');

    if (separator == std::string::npos) {
        throw std::runtime_error(
            "INVALID_REQUEST"
        );
    }

    PromptRecord record;

    record.instruction = trim(
        raw_line.substr(0, separator)
    );

    record.tokens = features(record.instruction);

    const auto payload = parse_payload_typed(
        raw_line.substr(separator + 1),
        decimals,
        &record.has_decimal
    );

    record.image = payload.image;
    record.values = payload.values;
    record.image_rows = payload.image_rows;

    return record;
}

struct Example {
    std::string instruction;
    Values values;
    Integer expected = 0;
};

std::vector<Example> load_examples(
    const std::string& path
) {
    const auto records = load_challenge_records(path);

    std::vector<Example> result;
    result.reserve(records.size());

    for (const auto& record : records) {
        result.push_back(
            Example{
                record.instruction,
                record.values,
                record.expected
            }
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

    struct PackedIndex {
        bool valid = false;
        std::size_t words = 0;
        std::array<std::vector<std::uint64_t>, EXPERT_COUNT>
            positive{};
        std::array<std::vector<std::uint64_t>, EXPERT_COUNT>
            negative{};
        std::unordered_map<std::string, std::size_t> index;
    };

    Weights scores_loop(
        const std::set<std::string>& tokens
    ) const {
        Weights result{};

        for (const auto& token : tokens) {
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

    Weights scores_popcount(
        const std::set<std::string>& tokens
    ) const {
        if (!packed_.valid) {
            return scores_loop(tokens);
        }

        Weights result{};
        std::array<std::uint64_t, MAX_PACKED_WORDS> mask;

        for (
            std::size_t w = 0;
            w < packed_.words;
            ++w
        ) {
            mask[w] = 0;
        }

        for (const auto& token : tokens) {
            const auto it = packed_.index.find(token);

            if (it == packed_.index.end()) {
                continue;
            }

            mask[it->second >> 6] |=
                1ULL << (it->second & 63);
        }

        for (
            std::size_t e = 0;
            e < EXPERT_COUNT;
            ++e
        ) {
            Integer score = 0;

            for (
                std::size_t w = 0;
                w < packed_.words;
                ++w
            ) {
                score += std::popcount(
                    mask[w] & packed_.positive[e][w]
                );
                score -= std::popcount(
                    mask[w] & packed_.negative[e][w]
                );
            }

            result[e] = score;
        }

        return result;
    }

    Weights scores_from_tokens(
        const std::set<std::string>& tokens
    ) const {
        if (
            packed_.valid &&
            tokens.size() > 2 * packed_.words
        ) {
            return scores_popcount(tokens);
        }

        return scores_loop(tokens);
    }

    Weights scores(
        const std::string& instruction
    ) const {
        return scores_from_tokens(token_features(instruction));
    }

    Weights scores_loop_of(
        const std::string& instruction
    ) const {
        return scores_loop(token_features(instruction));
    }

    Weights scores_popcount_of(
        const std::string& instruction
    ) const {
        return scores_popcount(token_features(instruction));
    }

    RoutingDecision predict(
        const std::string& instruction
    ) const {
        return predict_mode(instruction, true);
    }

    RoutingDecision predict_loop(
        const std::string& instruction
    ) const {
        return predict_mode(instruction, false);
    }

    RoutingDecision predict_opt_in(
        const std::string& instruction,
        bool fuzzy,
        bool synonyms
    ) const {
        if (!fuzzy && !synonyms) {
            return predict(instruction);
        }

        const auto raw_tokens = features(instruction);

        for (const auto& token : raw_tokens) {
            if (
                token == "jangan" ||
                token == "bukan" ||
                token == "tidak" ||
                token == "not"
            ) {
                return RoutingDecision{};
            }
        }

        return predict_tokens(
            opt_in_token_features(instruction, fuzzy, synonyms),
            true
        );
    }

    RoutingDecision predict_fuzzy(
        const std::string& instruction
    ) const {
        return predict_opt_in(instruction, true, false);
    }

    struct TokenExplanation {
        std::string raw;
        std::string normalized;
        std::string feature;
    };

    struct Explanation {
        std::vector<TokenExplanation> tokens;
        std::set<std::string> features;
        Weights scores{};
        RoutingDecision decision;
    };

    std::vector<TokenExplanation> explain_tokens(
        const std::string& instruction,
        bool fuzzy,
        bool synonyms
    ) const {
        std::vector<TokenExplanation> result;

        for (const auto& token : features(instruction)) {
            TokenExplanation item;
            item.raw = token;
            item.normalized = normalize_token(token);

            if (weights_.contains(item.normalized)) {
                item.feature = item.normalized;
            } else if (synonyms) {
                item.feature = synonym_match(item.normalized);
            }

            if (item.feature.empty() && fuzzy) {
                item.feature = fuzzy_match(item.normalized);
            }

            result.push_back(item);
        }

        return result;
    }

    Explanation explain(
        const std::string& instruction,
        bool fuzzy,
        bool synonyms
    ) const {
        Explanation result;
        result.tokens = explain_tokens(instruction, fuzzy, synonyms);
        result.features = opt_in_token_features(instruction, fuzzy, synonyms);
        result.scores = scores_from_tokens(result.features);
        result.decision = predict_opt_in(instruction, fuzzy, synonyms);
        return result;
    }

    bool uses_popcount() const {
        return packed_.valid;
    }

    std::vector<std::string> feature_names() const {
        std::vector<std::string> names;
        names.reserve(weights_.size());

        for (const auto& [token, row] : weights_) {
            (void)row;
            names.push_back(token);
        }

        return names;
    }

private:
    RoutingDecision predict_mode(
        const std::string& instruction,
        bool prefer_popcount
    ) const {
        const auto raw_tokens = features(instruction);

        for (const auto& token : raw_tokens) {
            if (
                token == "jangan" ||
                token == "bukan" ||
                token == "tidak" ||
                token == "not"
            ) {
                return RoutingDecision{};
            }
        }

        return predict_tokens(
            token_features(instruction),
            prefer_popcount
        );
    }

    RoutingDecision predict_tokens(
        const std::set<std::string>& tokens,
        bool prefer_popcount
    ) const {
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

        const Weights current = prefer_popcount
            ? scores_from_tokens(tokens)
            : scores_loop(tokens);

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

public:
    bool learn(
        const std::string& instruction,
        std::size_t target
    ) {
        if (target >= EXPERT_COUNT) {
            throw std::runtime_error(
                "Invalid training target"
            );
        }

        const auto tokens = token_features(instruction);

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

        rebuild_packed();
        return true;
    }

    std::size_t train(
        const std::vector<Example>& examples,
        bool announce = true,
        std::map<std::string, std::string>* discovered_out = nullptr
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

            if (discovered_out != nullptr) {
                (*discovered_out)[instruction] =
                    std::string(EXPERT_NAMES[target]);
            }

            if (announce) {
                std::cout
                    << "DISCOVERED "
                    << instruction
                    << " -> "
                    << EXPERT_NAMES[target]
                    << '\n';
            }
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

                if (announce) {
                    std::cout
                        << "TRAINING_CONVERGED "
                        << epoch + 1
                        << " epochs\n";
                }

                rebuild_packed();
                return epoch + 1;
            }
        }

        throw std::runtime_error(
            "Router did not converge within epoch budget"
        );
    }

    void save(
        const std::string& path,
        bool force = false
    ) const {
        if (weights_.empty()) {
            throw std::runtime_error(
                "Cannot save empty router"
            );
        }

        // Refuse ordinary overwrite of an existing
        // readable candidate artifact unless forced.
        if (!force) {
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

    void save_packed(
        const std::string& path,
        bool force = false
    ) const {
        if (weights_.empty()) {
            throw std::runtime_error(
                "Cannot save empty router"
            );
        }

        if (!force) {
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
                "Cannot create RB1W2 model"
            );
        }

        out.write("RB1W2", 5);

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
                    "Token too long for RB1W2"
                );
            }

            std::size_t positive = 15;
            std::size_t negative = 15;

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
                    positive | (negative << 4)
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
                "RB1W2 write failed"
            );
        }

        out.close();

        if (!out) {
            throw std::runtime_error(
                "RB1W2 close failed"
            );
        }
    }

    static Router load_packed(
        std::istream& input,
        bool wide = true
    ) {
        const std::string format = wide ? "RB1W2" : "RB1W1";
        const std::size_t mask = wide ? 15 : 7;
        const std::size_t sentinel = mask;

        const std::uint16_t count = read_u16_le(input);
        const unsigned char experts = read_u8(input);

        if (wide) {
            if (experts < 6 || experts > EXPERT_COUNT) {
                throw std::runtime_error(
                    "Unsupported " + format + " expert count"
                );
            }
        } else if (experts != 6) {
            throw std::runtime_error(
                "Unsupported " + format + " expert count"
            );
        }

        const std::size_t expected_experts = experts;

        if (count == 0 || count > MAX_FEATURES) {
            throw std::runtime_error(
                "Invalid " + format + " feature count"
            );
        }

        Router router;
        router.profile_ = format;

        for (std::size_t f = 0; f < count; ++f) {
            const unsigned char length = read_u8(input);

            if (length == 0 || length > MAX_INSTRUCTION) {
                throw std::runtime_error(
                    "Invalid " + format + " token length"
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
                    "Truncated " + format + " token"
                );
            }

            const unsigned char code = read_u8(input);
            const std::size_t positive = code & mask;
            const std::size_t negative =
                (code >> (wide ? 4 : 3)) & mask;

            if (
                positive >= expected_experts &&
                positive != sentinel
            ) {
                throw std::runtime_error(
                    "Invalid " + format + " positive expert"
                );
            }

            if (
                negative >= expected_experts &&
                negative != sentinel
            ) {
                throw std::runtime_error(
                    "Invalid " + format + " negative expert"
                );
            }

            if (
                positive == negative &&
                positive < expected_experts
            ) {
                throw std::runtime_error(
                    "Invalid " + format + " code"
                );
            }

            const auto parsed = features(token);

            if (
                parsed.size() != 1 ||
                *parsed.begin() != token
            ) {
                throw std::runtime_error(
                    "Invalid " + format + " feature"
                );
            }

            if (router.weights_.contains(token)) {
                throw std::runtime_error(
                    "Duplicate " + format + " feature"
                );
            }

            Weights row{};

            if (positive < expected_experts) {
                row[positive] = 1;
            }

            if (negative < expected_experts) {
                row[negative] = -1;
            }

            router.weights_[token] = row;
        }

        if (input.peek() != std::char_traits<char>::eof()) {
            throw std::runtime_error(
                "Unexpected trailing " + format + " data"
            );
        }

        if (input.bad()) {
            throw std::runtime_error(
                format + " read failed"
            );
        }

        router.rebuild_packed();
        return router;
    }

    static Router load_text(std::istream& input) {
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

        router.rebuild_packed();
        return router;
    }

    static Router load_bytes(
        const std::vector<std::uint8_t>& bytes
    ) {
        if (bytes.empty()) {
            throw std::runtime_error(
                "Unsupported RBN profile"
            );
        }

        const std::string_view data(
            reinterpret_cast<const char*>(bytes.data()),
            bytes.size()
        );

        if (
            data.starts_with("RB1W1") ||
            data.starts_with("RB1W2")
        ) {
            const bool wide = data.starts_with("RB1W2");

            std::istringstream input(
                std::string(
                    reinterpret_cast<const char*>(bytes.data()),
                    bytes.size()
                )
            );

            input.seekg(5);

            return load_packed(input, wide);
        }

        if (data.starts_with("RBN3CORE")) {
            throw std::runtime_error(
                "RBN3CORE is not a router model"
            );
        }

        std::istringstream input(
            std::string(
                reinterpret_cast<const char*>(bytes.data()),
                bytes.size()
            )
        );

        return load_text(input);
    }

    static Router load(const std::string& path) {
        return load_bytes(
            read_file_bytes(path, MAX_DATA_BYTES)
        );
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
    std::string normalize_token(
        const std::string& token
    ) const {
        if (weights_.contains(token)) {
            return token;
        }

        const auto& aliases = alias_table();
        const auto alias = aliases.find(token);

        if (
            alias != aliases.end() &&
            weights_.contains(alias->second)
        ) {
            return alias->second;
        }

        static constexpr std::array<std::string_view, 7>
            PREFIXES = {
                "me", "men", "meng", "mem", "di", "ber", "pe"
            };

        static constexpr std::array<std::string_view, 6>
            SUFFIXES = {
                "kanlah", "kan", "lah", "nya", "i", "an"
            };

        std::vector<std::string> bases{token};

        for (std::string_view prefix : PREFIXES) {
            if (
                token.size() > prefix.size() + 2 &&
                token.starts_with(prefix)
            ) {
                bases.push_back(token.substr(prefix.size()));
            }
        }

        std::set<std::string> candidates;

        for (const auto& base : bases) {
            if (weights_.contains(base)) {
                candidates.insert(base);
            }

            const auto base_alias = aliases.find(base);

            if (
                base_alias != aliases.end() &&
                weights_.contains(base_alias->second)
            ) {
                candidates.insert(base_alias->second);
            }

            for (std::string_view suffix : SUFFIXES) {
                if (
                    base.size() <= suffix.size() + 2 ||
                    !base.ends_with(suffix)
                ) {
                    continue;
                }

                const std::string stem = base.substr(
                    0,
                    base.size() - suffix.size()
                );

                if (weights_.contains(stem)) {
                    candidates.insert(stem);
                }

                const auto stem_alias = aliases.find(stem);

                if (
                    stem_alias != aliases.end() &&
                    weights_.contains(stem_alias->second)
                ) {
                    candidates.insert(stem_alias->second);
                }
            }
        }

        if (candidates.size() == 1) {
            return *candidates.begin();
        }

        return token;
    }

    std::set<std::string> token_features(
        const std::string& instruction
    ) const {
        std::set<std::string> result;

        for (const auto& token : features(instruction)) {
            result.insert(normalize_token(token));
        }

        return result;
    }

    static std::size_t edit_distance(
        const std::string& a,
        const std::string& b
    ) {
        std::vector<std::size_t> previous(b.size() + 1);
        std::vector<std::size_t> current(b.size() + 1);

        for (std::size_t j = 0; j <= b.size(); ++j) {
            previous[j] = j;
        }

        for (std::size_t i = 1; i <= a.size(); ++i) {
            current[0] = i;

            for (std::size_t j = 1; j <= b.size(); ++j) {
                const std::size_t cost =
                    a[i - 1] == b[j - 1] ? 0 : 1;

                current[j] = std::min({
                    previous[j] + 1,
                    current[j - 1] + 1,
                    previous[j - 1] + cost
                });
            }

            previous.swap(current);
        }

        return previous[b.size()];
    }

    std::string fuzzy_match(
        const std::string& token
    ) const {
        if (token.size() < 3) {
            return {};
        }

        std::size_t best_score = 0;
        std::string best_token;
        std::size_t ties = 0;

        const auto consider = [&](
            const std::string& candidate,
            const std::string& target
        ) {
            const std::size_t max_len =
                std::max(token.size(), candidate.size());

            if (max_len == 0) {
                return;
            }

            const std::size_t distance =
                edit_distance(token, candidate);

            if (distance >= max_len) {
                return;
            }

            const std::size_t score =
                ((max_len - distance) * 10000) / max_len;

            if (score > best_score) {
                best_score = score;
                best_token = target;
                ties = 1;
            } else if (score == best_score) {
                if (target != best_token) {
                    ++ties;
                }
            }
        };

        for (const auto& [candidate, row] : weights_) {
            (void)row;
            consider(candidate, candidate);
        }

        const auto& aliases = alias_table();

        for (const auto& [alias, target] : aliases) {
            if (weights_.contains(target)) {
                consider(alias, target);
            }
        }

        if (best_score >= 7500 && ties == 1) {
            return best_token;
        }

        return {};
    }

    std::string synonym_match(
        const std::string& token
    ) const {
        const auto& synonyms = synonym_table();
        const auto direct = synonyms.find(token);

        if (
            direct != synonyms.end() &&
            weights_.contains(direct->second)
        ) {
            return direct->second;
        }

        static constexpr std::array<std::string_view, 7>
            PREFIXES = {
                "me", "men", "meng", "mem", "di", "ber", "pe"
            };

        static constexpr std::array<std::string_view, 6>
            SUFFIXES = {
                "kanlah", "kan", "lah", "nya", "i", "an"
            };

        std::vector<std::string> bases{token};

        for (std::string_view prefix : PREFIXES) {
            if (
                token.size() > prefix.size() + 2 &&
                token.starts_with(prefix)
            ) {
                bases.push_back(token.substr(prefix.size()));
            }
        }

        std::set<std::string> candidates;

        for (const auto& base : bases) {
            const auto base_synonym = synonyms.find(base);

            if (
                base_synonym != synonyms.end() &&
                weights_.contains(base_synonym->second)
            ) {
                candidates.insert(base_synonym->second);
            }

            for (std::string_view suffix : SUFFIXES) {
                if (
                    base.size() <= suffix.size() + 2 ||
                    !base.ends_with(suffix)
                ) {
                    continue;
                }

                const std::string stem = base.substr(
                    0,
                    base.size() - suffix.size()
                );
                const auto stem_synonym = synonyms.find(stem);

                if (
                    stem_synonym != synonyms.end() &&
                    weights_.contains(stem_synonym->second)
                ) {
                    candidates.insert(stem_synonym->second);
                }
            }
        }

        if (candidates.size() == 1) {
            return *candidates.begin();
        }

        return {};
    }

    std::set<std::string> opt_in_token_features(
        const std::string& instruction,
        bool fuzzy,
        bool synonyms
    ) const {
        std::set<std::string> result;

        for (const auto& token : features(instruction)) {
            const std::string normalized =
                normalize_token(token);

            if (weights_.contains(normalized)) {
                result.insert(normalized);
                continue;
            }

            if (synonyms) {
                const std::string matched =
                    synonym_match(normalized);

                if (!matched.empty()) {
                    result.insert(matched);
                    continue;
                }
            }

            if (fuzzy) {
                const std::string matched =
                    fuzzy_match(normalized);

                if (!matched.empty()) {
                    result.insert(matched);
                }
            }
        }

        return result;
    }

    static constexpr std::size_t MAX_PACKED_WORDS =
        (MAX_FEATURES + 63) / 64;

    void rebuild_packed() {
        packed_ = PackedIndex{};

        if (
            weights_.empty() ||
            weights_.size() > MAX_FEATURES
        ) {
            return;
        }

        const std::size_t words =
            (weights_.size() + 63) / 64;

        for (
            std::size_t e = 0;
            e < EXPERT_COUNT;
            ++e
        ) {
            packed_.positive[e].assign(words, 0);
            packed_.negative[e].assign(words, 0);
        }

        std::size_t feature = 0;

        for (const auto& [token, row] : weights_) {
            std::size_t positives = 0;
            std::size_t negatives = 0;

            for (Integer weight : row) {
                if (weight == 1) {
                    ++positives;
                } else if (weight == -1) {
                    ++negatives;
                } else if (weight != 0) {
                    packed_ = PackedIndex{};
                    return;
                }
            }

            if (positives > 1 || negatives > 1) {
                packed_ = PackedIndex{};
                return;
            }

            const std::size_t word = feature >> 6;
            const std::uint64_t bit =
                1ULL << (feature & 63);

            for (
                std::size_t e = 0;
                e < EXPERT_COUNT;
                ++e
            ) {
                if (row[e] == 1) {
                    packed_.positive[e][word] |= bit;
                } else if (row[e] == -1) {
                    packed_.negative[e][word] |= bit;
                }
            }

            packed_.index[token] = feature;
            ++feature;
        }

        packed_.words = words;
        packed_.valid = true;
    }

    Storage weights_;
    PackedIndex packed_;
    std::string profile_ = "RB1_ROUTER_LAB_V1";
};

struct LutSummary {
    std::size_t features = 0;
    std::size_t states = 0;
    std::size_t known = 0;
    std::size_t unknown = 0;
    std::array<std::size_t, EXPERT_COUNT> per_expert{};
    std::size_t table_bytes = 0;
    std::size_t lut6_table = 0;
    bool equivalent = false;
};

std::string lut_instruction(
    const std::vector<std::string>& names,
    std::size_t state
) {
    std::string instruction;

    for (
        std::size_t i = 0;
        i < names.size();
        ++i
    ) {
        if (((state >> i) & 1ULL) == 0) {
            continue;
        }

        if (!instruction.empty()) {
            instruction += ' ';
        }

        instruction += names[i];
    }

    return instruction;
}

LutSummary synthesize_lut(const Router& router) {
    const auto names = router.feature_names();

    if (names.empty() || names.size() > 16) {
        throw std::runtime_error(
            "LUT synthesis requires 1..16 features"
        );
    }

    for (const auto& name : names) {
        const auto parsed = features(name);

        if (
            parsed.size() != 1 ||
            *parsed.begin() != name ||
            name == "jangan" ||
            name == "bukan" ||
            name == "tidak" ||
            name == "not"
        ) {
            throw std::runtime_error(
                "LUT synthesis requires plain features"
            );
        }
    }

    LutSummary summary;
    summary.features = names.size();
    summary.states = std::size_t{1} << names.size();

    bool equivalent = true;

    for (
        std::size_t state = 0;
        state < summary.states;
        ++state
    ) {
        const auto instruction =
            lut_instruction(names, state);

        const auto decision = router.predict(instruction);
        const auto reference = router.predict_loop(instruction);

        if (
            decision.known != reference.known ||
            decision.expert != reference.expert ||
            decision.margin != reference.margin
        ) {
            equivalent = false;
        }

        if (!decision.known) {
            ++summary.unknown;
            continue;
        }

        ++summary.known;
        ++summary.per_expert[decision.expert];
    }

    summary.table_bytes =
        (summary.states * 3 + 7) / 8;
    summary.lut6_table =
        ((summary.states + 63) / 64) * 3;
    summary.equivalent = equivalent;

    return summary;
}

void print_lut(const LutSummary& summary) {
    std::cout
        << "LUT_FEATURES=" << summary.features << '\n'
        << "LUT_STATES=" << summary.states << '\n'
        << "LUT_KNOWN=" << summary.known << '\n'
        << "LUT_UNKNOWN=" << summary.unknown << '\n'
        << "LUT_PER_EXPERT=";

    for (
        std::size_t e = 0;
        e < EXPERT_COUNT;
        ++e
    ) {
        if (e > 0) {
            std::cout << ',';
        }

        std::cout
            << EXPERT_NAMES[e]
            << ':'
            << summary.per_expert[e];
    }

    std::cout
        << '\n'
        << "LUT_TABLE_BYTES=" << summary.table_bytes << '\n'
        << "LUT6_TABLE=" << summary.lut6_table << '\n'
        << "LUT_EQUIVALENT="
        << (summary.equivalent ? 1 : 0) << '\n';
}

std::string lut_summary_json(const LutSummary& summary) {
    std::ostringstream json;
    json
        << "{\"features\":" << summary.features
        << ",\"states\":" << summary.states
        << ",\"known\":" << summary.known
        << ",\"unknown\":" << summary.unknown
        << ",\"per_expert\":{";

    for (
        std::size_t e = 0;
        e < EXPERT_COUNT;
        ++e
    ) {
        if (e > 0) {
            json << ',';
        }

        json
            << '\"'
            << EXPERT_NAMES[e]
            << "\":"
            << summary.per_expert[e];
    }

    json
        << "},\"table_bytes\":" << summary.table_bytes
        << ",\"lut6_table\":" << summary.lut6_table
        << ",\"equivalent\":"
        << (summary.equivalent ? "true" : "false")
        << '}';

    return json.str();
}

void print_lut_json(const LutSummary& summary) {
    std::cout << lut_summary_json(summary) << '\n';
}

struct VaultLink {
    std::string path;
    std::string expert;
    std::size_t bytes = 0;
};

struct VaultSummary {
    std::string base;
    std::vector<VaultLink> links;
    std::size_t total_bytes = 0;
};

VaultSummary load_vault(const std::string& index_path) {
    std::ifstream input(index_path);

    if (!input) {
        throw std::runtime_error(
            "Cannot open vault index: " + index_path
        );
    }

    const std::filesystem::path base_dir =
        std::filesystem::path(index_path).parent_path();

    VaultSummary summary;
    std::set<std::string> seen_links;
    std::string line;
    bool seen_version = false;

    while (std::getline(input, line)) {
        if (!line.empty() && line.back() == '\r') {
            line.pop_back();
        }

        const std::string trimmed = trim(line);

        if (trimmed.empty() || trimmed[0] == '#') {
            continue;
        }

        std::istringstream fields(trimmed);
        std::string kind;
        fields >> kind;

        if (!seen_version) {
            std::string value;

            if (
                kind != "VERSION" ||
                !(fields >> value) ||
                value != "1"
            ) {
                throw std::runtime_error(
                    "Vault index must start with VERSION 1"
                );
            }

            seen_version = true;
            continue;
        }

        if (kind == "BASE") {
            std::string path;

            if (!(fields >> path)) {
                throw std::runtime_error("Malformed BASE line");
            }

            if (!summary.base.empty()) {
                throw std::runtime_error("Duplicate BASE entry");
            }

            summary.base = path;
            continue;
        }

        if (kind == "LINK") {
            VaultLink link;
            Integer bytes = 0;

            if (!(fields >> link.path >> link.expert >> bytes)) {
                throw std::runtime_error("Malformed LINK line");
            }

            if (bytes < 0) {
                throw std::runtime_error("Negative LINK size");
            }

            if (!seen_links.insert(link.path).second) {
                throw std::runtime_error(
                    "Duplicate LINK entry: " + link.path
                );
            }

            expert_id(link.expert);
            link.bytes = static_cast<std::size_t>(bytes);
            summary.links.push_back(link);
            continue;
        }

        throw std::runtime_error(
            "Unknown vault entry: " + kind
        );
    }

    if (!seen_version) {
        throw std::runtime_error("Vault index is empty");
    }

    if (summary.base.empty()) {
        throw std::runtime_error("Vault index has no BASE entry");
    }

    const auto check_file =
        [&](const std::string& relative, long long expected) {
            const std::filesystem::path full =
                base_dir / std::filesystem::path(relative);

            if (!std::filesystem::exists(full)) {
                throw std::runtime_error(
                    "Vault file missing: " + relative
                );
            }

            const auto size = static_cast<long long>(
                std::filesystem::file_size(full)
            );

            if (expected >= 0 && size != expected) {
                throw std::runtime_error(
                    "Vault size mismatch for " + relative
                );
            }

            Router::load(full.string());
            summary.total_bytes +=
                static_cast<std::size_t>(size);
        };

    check_file(summary.base, -1);

    for (const auto& link : summary.links) {
        check_file(
            link.path,
            static_cast<long long>(link.bytes)
        );
    }

    return summary;
}

std::string json_escape(const std::string& value);

void print_vault_summary(const VaultSummary& summary, bool json) {
    if (json) {
        std::cout
            << "{\"base\":\""
            << json_escape(summary.base) << '"'
            << ",\"links\":[";

        bool first = true;

        for (const auto& link : summary.links) {
            if (!first) {
                std::cout << ',';
            }

            first = false;

            std::cout
                << "{\"path\":\""
                << json_escape(link.path)
                << "\",\"expert\":\""
                << json_escape(link.expert)
                << "\",\"bytes\":" << link.bytes
                << '}';
        }

        std::cout
            << "],\"total_bytes\":"
            << summary.total_bytes
            << '}' << '\n';
        return;
    }

    std::cout
        << "VAULT_BASE=" << summary.base << '\n'
        << "VAULT_LINKS=" << summary.links.size() << '\n'
        << "VAULT_TOTAL_BYTES="
        << summary.total_bytes << '\n'
        << "VAULT_OK\n";
}

VaultSummary add_vault_link(
    const std::string& index_path,
    const std::string& model_path,
    const std::string& expert
) {
    const VaultSummary current = load_vault(index_path);
    expert_id(expert);

    const std::filesystem::path index_file(index_path);
    const std::filesystem::path base_dir =
        index_file.parent_path().empty()
            ? std::filesystem::path(".")
            : index_file.parent_path();
    const std::filesystem::path model_file(model_path);

    if (!std::filesystem::exists(model_file)) {
        throw std::runtime_error(
            "Vault file missing: " + model_path
        );
    }

    const std::filesystem::path canonical_base =
        std::filesystem::weakly_canonical(base_dir);
    const std::filesystem::path canonical_model =
        std::filesystem::weakly_canonical(model_file);
    const std::filesystem::path relative =
        canonical_model.lexically_relative(canonical_base);

    if (
        relative.empty() ||
        relative.is_absolute() ||
        *relative.begin() == ".."
    ) {
        throw std::runtime_error(
            "Model must be inside vault directory: " + model_path
        );
    }

    const std::string relative_text = relative.generic_string();

    if (relative_text == current.base) {
        throw std::runtime_error(
            "BASE cannot become a LINK: " + relative_text
        );
    }

    for (const auto& link : current.links) {
        if (link.path == relative_text) {
            throw std::runtime_error(
                "Duplicate LINK entry: " + relative_text
            );
        }
    }

    Router::load(canonical_model.string());

    const auto size = static_cast<long long>(
        std::filesystem::file_size(canonical_model)
    );

    std::ifstream input(index_file);
    std::string content(
        (std::istreambuf_iterator<char>(input)),
        std::istreambuf_iterator<char>()
    );

    if (!content.empty() && content.back() != '\n') {
        content.push_back('\n');
    }

    content += "LINK " + relative_text + " " + expert + " " +
        std::to_string(size) + "\n";

    const std::filesystem::path temp_file(index_path + ".tmp");
    {
        std::ofstream output(temp_file, std::ios::binary | std::ios::trunc);

        if (!output) {
            throw std::runtime_error(
                "Cannot write vault index: " + index_path
            );
        }

        output << content;

        if (!output) {
            std::error_code remove_error;
            std::filesystem::remove(temp_file, remove_error);
            throw std::runtime_error(
                "Cannot write vault index: " + index_path
            );
        }
    }

    std::error_code rename_error;
    std::filesystem::rename(temp_file, index_file, rename_error);

    if (rename_error) {
        std::error_code remove_error;
        std::filesystem::remove(temp_file, remove_error);
        throw std::runtime_error(
            "Cannot replace vault index: " + index_path
        );
    }

    return load_vault(index_path);
}

struct BenchSummary {
    bool uses_popcount = false;
    std::size_t queries = 0;
    long long iterations = 0;
    double instr_loop_ns = 0.0;
    double instr_popcount_ns = 0.0;
    double instr_speedup = 0.0;
    double core_loop_ns = 0.0;
    double core_popcount_ns = 0.0;
    double core_speedup = 0.0;
    bool scores_identical = false;
    bool predictions_identical = false;
};

void print_bench_text(const BenchSummary& summary) {
    std::cout
        << "BENCH_USES_POPCOUNT="
        << (summary.uses_popcount ? 1 : 0) << '\n'
        << "BENCH_QUERIES=" << summary.queries << '\n'
        << "BENCH_ITERATIONS=" << summary.iterations << '\n'
        << "BENCH_INSTR_LOOP_NS=" << summary.instr_loop_ns << '\n'
        << "BENCH_INSTR_POPCOUNT_NS="
        << summary.instr_popcount_ns << '\n'
        << "BENCH_INSTR_SPEEDUP=" << summary.instr_speedup << '\n'
        << "BENCH_CORE_LOOP_NS=" << summary.core_loop_ns << '\n'
        << "BENCH_CORE_POPCOUNT_NS="
        << summary.core_popcount_ns << '\n'
        << "BENCH_CORE_SPEEDUP=" << summary.core_speedup << '\n'
        << "SCORES_IDENTICAL="
        << (summary.scores_identical ? 1 : 0) << '\n'
        << "PREDICTIONS_IDENTICAL="
        << (summary.predictions_identical ? 1 : 0) << '\n';
}

void print_bench_json(const BenchSummary& summary) {
    std::cout
        << "{\"uses_popcount\":"
        << (summary.uses_popcount ? "true" : "false")
        << ",\"queries\":" << summary.queries
        << ",\"iterations\":" << summary.iterations
        << ",\"instr_loop_ns\":" << summary.instr_loop_ns
        << ",\"instr_popcount_ns\":" << summary.instr_popcount_ns
        << ",\"instr_speedup\":" << summary.instr_speedup
        << ",\"core_loop_ns\":" << summary.core_loop_ns
        << ",\"core_popcount_ns\":" << summary.core_popcount_ns
        << ",\"core_speedup\":" << summary.core_speedup
        << ",\"scores_identical\":"
        << (summary.scores_identical ? "true" : "false")
        << ",\"predictions_identical\":"
        << (summary.predictions_identical ? "true" : "false")
        << '}' << '\n';
}

BenchSummary run_bench(
    const Router& router,
    long long iterations
) {
    const std::array<std::string, 7> queries = {
        "jumlahkan",
        "terbesar",
        "jumlahkan add",
        "jangan jumlahkan",
        "terbesar maximum",
        "energi jumlahkan",
        "jumlahkan add terbesar maximum terkecil "
        "minimum banyaknya count rentang spread energi"
    };

    bool scores_same = true;
    bool decisions_same = true;
    std::vector<std::set<std::string>> token_sets;
    token_sets.reserve(queries.size());

    for (const auto& query : queries) {
        if (
            router.scores_loop_of(query) !=
            router.scores_popcount_of(query)
        ) {
            scores_same = false;
        }

        const auto packed_decision = router.predict(query);
        const auto loop_decision = router.predict_loop(query);

        if (
            packed_decision.known != loop_decision.known ||
            packed_decision.expert != loop_decision.expert ||
            packed_decision.margin != loop_decision.margin
        ) {
            decisions_same = false;
        }

        token_sets.push_back(features(query));
    }

    volatile Integer sink = 0;

    const auto measure = [&](
        bool popcount_phase,
        bool core_only
    ) {
        const auto start = std::chrono::steady_clock::now();

        for (
            long long it = 0;
            it < iterations;
            ++it
        ) {
            for (
                std::size_t i = 0;
                i < queries.size();
                ++i
            ) {
                const std::size_t index =
                    (i +
                     static_cast<std::size_t>(
                        sink & 1
                     )) %
                    queries.size();

                Weights scores;

                if (core_only) {
                    scores = popcount_phase
                        ? router.scores_popcount(token_sets[index])
                        : router.scores_loop(token_sets[index]);
                } else {
                    scores = popcount_phase
                        ? router.scores_popcount_of(queries[index])
                        : router.scores_loop_of(queries[index]);
                }

                sink += scores[0];
                std::atomic_signal_fence(
                    std::memory_order_seq_cst
                );
            }
        }

        const auto finish =
            std::chrono::steady_clock::now();

        const double calls =
            static_cast<double>(iterations) *
            static_cast<double>(queries.size());

        return std::chrono::duration<double, std::nano>(
            finish - start
        ).count() / calls;
    };

    const double instr_loop = measure(false, false);
    const double instr_popcount = measure(true, false);
    const double core_loop = measure(false, true);
    const double core_popcount = measure(true, true);

    BenchSummary summary;
    summary.uses_popcount = router.uses_popcount();
    summary.queries = queries.size();
    summary.iterations = iterations;
    summary.instr_loop_ns = instr_loop;
    summary.instr_popcount_ns = instr_popcount;
    summary.instr_speedup = instr_popcount > 0
        ? instr_loop / instr_popcount
        : 0.0;
    summary.core_loop_ns = core_loop;
    summary.core_popcount_ns = core_popcount;
    summary.core_speedup = core_popcount > 0
        ? core_loop / core_popcount
        : 0.0;
    summary.scores_identical = scores_same;
    summary.predictions_identical = decisions_same;
    return summary;
}

const char* rbn3_modality_name(std::uint8_t modality) {
    switch (modality) {
        case 1: return "text";
        case 2: return "code";
        case 3: return "cad";
        case 4: return "audio";
        case 5: return "vision";
        case 6: return "agent";
        case 7: return "tool";
        default: return "unknown";
    }
}

struct RbnDocument {
    std::string profile;
    std::uint32_t version = 1;
    std::string sections;
    std::optional<Router> router;
    std::size_t blocks = 0;
    std::string modalities;
    std::string tip_hash;
    bool valid = false;
};

class RbnReader {
public:
    static RbnDocument read_file(const std::string& path) {
        return read_bytes(
            read_file_bytes(path, MAX_DATA_BYTES)
        );
    }

    static RbnDocument read_bytes(
        const std::vector<std::uint8_t>& bytes
    ) {
        if (bytes.empty()) {
            throw std::runtime_error(
                "Unsupported RBN profile"
            );
        }

        const std::string_view data(
            reinterpret_cast<const char*>(bytes.data()),
            bytes.size()
        );

        if (
            data.starts_with("RB1W1") ||
            data.starts_with("RB1W2")
        ) {
            const bool wide = data.starts_with("RB1W2");

            RbnDocument document;
            document.profile = wide ? "RB1W2" : "RB1W1";
            document.version = wide ? 2 : 1;
            document.sections = "router_weights";
            document.router = Router::load_bytes(bytes);
            document.valid = true;
            return document;
        }

        if (data.starts_with("RBN3CORE")) {
            return parse_rbn3core(bytes);
        }

        RbnDocument document;
        document.profile = "RB1_ROUTER_LAB_V1";
        document.version = 1;
        document.sections = "router_weights";
        document.router = Router::load_bytes(bytes);
        document.valid = true;
        return document;
    }

private:
    static RbnDocument parse_rbn3core(
        const std::vector<std::uint8_t>& bytes
    ) {
        constexpr std::size_t HEADER_SIZE = 64;
        constexpr std::size_t METADATA_SIZE = 84;
        constexpr std::size_t TRAILER_SIZE = 48;

        constexpr std::array<std::uint8_t, 21>
            GENESIS_LABEL = {
                'R', 'B', 'N', '3', ' ', 'g', 'e', 'n',
                'e', 's', 'i', 's', ' ', 'v', '1',
                0, 0, 0, 0, 0, 0
            };

        constexpr std::array<std::uint8_t, 8>
            END_BLOCK = {
                'E', 'N', 'D', 'B', 'L', 'O', 'C', 'K'
            };

        if (bytes.size() < HEADER_SIZE) {
            throw std::runtime_error(
                "Truncated RBN3CORE header"
            );
        }

        std::size_t pos = 8;

        const std::uint32_t version =
            read_u32_le_bytes(
                bytes,
                pos,
                "Truncated RBN3CORE header"
            );

        const std::uint32_t flags =
            read_u32_le_bytes(
                bytes,
                pos,
                "Truncated RBN3CORE header"
            );

        const std::uint64_t genesis_timestamp =
            read_u64_le_bytes(
                bytes,
                pos,
                "Truncated RBN3CORE header"
            );

        const std::uint64_t total_blocks =
            read_u64_le_bytes(
                bytes,
                pos,
                "Truncated RBN3CORE header"
            );

        if (bytes.size() - pos < 32) {
            throw std::runtime_error(
                "Truncated RBN3CORE header"
            );
        }

        Sha256Digest genesis_hash{};

        std::copy_n(
            bytes.begin() + static_cast<std::ptrdiff_t>(pos),
            32,
            genesis_hash.begin()
        );

        pos += 32;

        if (version != 1) {
            throw std::runtime_error(
                "Unsupported RBN3CORE version"
            );
        }

        if (flags != 0) {
            throw std::runtime_error(
                "Invalid RBN3CORE flags"
            );
        }

        if (genesis_timestamp != 0) {
            throw std::runtime_error(
                "Invalid RBN3CORE genesis timestamp"
            );
        }

        if (
            genesis_hash !=
            sha256(
                GENESIS_LABEL.data(),
                GENESIS_LABEL.size()
            )
        ) {
            throw std::runtime_error(
                "Invalid RBN3CORE genesis hash"
            );
        }

        if (
            total_blocks >
            (bytes.size() - HEADER_SIZE) /
                (METADATA_SIZE + TRAILER_SIZE)
        ) {
            throw std::runtime_error(
                "Invalid RBN3CORE block count"
            );
        }

        Sha256Digest expected_prev = genesis_hash;
        std::string modalities;
        std::string tip_hash = to_hex(genesis_hash);

        for (
            std::uint64_t i = 0;
            i < total_blocks;
            ++i
        ) {
            if (bytes.size() - pos < METADATA_SIZE) {
                throw std::runtime_error(
                    "Truncated RBN3CORE block"
                );
            }

            const std::size_t metadata_start = pos;

            const std::uint64_t block_index =
                read_u64_le_bytes(
                    bytes,
                    pos,
                    "Truncated RBN3CORE block"
                );

            if (pos >= bytes.size()) {
                throw std::runtime_error(
                    "Truncated RBN3CORE block"
                );
            }

            const std::uint8_t modality = bytes[pos++];

            const std::uint16_t confidence =
                read_u16_le_bytes(
                    bytes,
                    pos,
                    "Truncated RBN3CORE block"
                );

            (void)confidence;

            if (pos >= bytes.size()) {
                throw std::runtime_error(
                    "Truncated RBN3CORE block"
                );
            }

            const std::uint8_t reserved = bytes[pos++];

            const std::uint64_t payload_size =
                read_u64_le_bytes(
                    bytes,
                    pos,
                    "Truncated RBN3CORE block"
                );

            if (bytes.size() - pos < 64) {
                throw std::runtime_error(
                    "Truncated RBN3CORE block"
                );
            }

            Sha256Digest prev_hash{};

            std::copy_n(
                bytes.begin() +
                    static_cast<std::ptrdiff_t>(pos),
                32,
                prev_hash.begin()
            );

            pos += 32;

            Sha256Digest payload_hash{};

            std::copy_n(
                bytes.begin() +
                    static_cast<std::ptrdiff_t>(pos),
                32,
                payload_hash.begin()
            );

            pos += 32;

            if (pos - metadata_start != METADATA_SIZE) {
                throw std::runtime_error(
                    "Invalid RBN3CORE metadata"
                );
            }

            if (block_index != i) {
                throw std::runtime_error(
                    "Invalid RBN3CORE block index"
                );
            }

            if (reserved != 0) {
                throw std::runtime_error(
                    "Invalid RBN3CORE reserved byte"
                );
            }

            if (modality < 1 || modality > 7) {
                throw std::runtime_error(
                    "Invalid RBN3CORE modality"
                );
            }

            if (payload_size > bytes.size() - pos) {
                throw std::runtime_error(
                    "Truncated RBN3CORE payload"
                );
            }

            const std::size_t payload_len =
                static_cast<std::size_t>(payload_size);

            if (
                bytes.size() - pos - payload_len <
                TRAILER_SIZE
            ) {
                throw std::runtime_error(
                    "Truncated RBN3CORE trailer"
                );
            }

            const std::uint8_t* payload_ptr =
                bytes.data() + pos;

            if (
                sha256(payload_ptr, payload_len) !=
                payload_hash
            ) {
                throw std::runtime_error(
                    "Invalid RBN3CORE payload hash"
                );
            }

            const std::uint64_t actual_crc =
                crc64_xz(payload_ptr, payload_len);

            pos += payload_len;

            const std::uint64_t stored_crc =
                read_u64_le_bytes(
                    bytes,
                    pos,
                    "Truncated RBN3CORE trailer"
                );

            if (actual_crc != stored_crc) {
                throw std::runtime_error(
                    "Invalid RBN3CORE payload CRC"
                );
            }

            if (bytes.size() - pos < 40) {
                throw std::runtime_error(
                    "Truncated RBN3CORE trailer"
                );
            }

            Sha256Digest stored_block_hash{};

            std::copy_n(
                bytes.begin() +
                    static_cast<std::ptrdiff_t>(pos),
                32,
                stored_block_hash.begin()
            );

            pos += 32;

            if (
                !std::equal(
                    END_BLOCK.begin(),
                    END_BLOCK.end(),
                    bytes.begin() +
                        static_cast<std::ptrdiff_t>(pos)
                )
            ) {
                throw std::runtime_error(
                    "Missing RBN3CORE ENDBLOCK"
                );
            }

            pos += 8;

            if (prev_hash != expected_prev) {
                throw std::runtime_error(
                    "Invalid RBN3CORE chain"
                );
            }

            Sha256 block_hasher;

            block_hasher.update(
                bytes.data() + metadata_start,
                METADATA_SIZE
            );

            if (payload_len > 0) {
                block_hasher.update(
                    payload_ptr,
                    payload_len
                );
            }

            std::array<std::uint8_t, 8> crc_bytes{};

            for (unsigned b = 0; b < 8; ++b) {
                crc_bytes[b] =
                    static_cast<std::uint8_t>(
                        stored_crc >> (8 * b)
                    );
            }

            block_hasher.update(
                crc_bytes.data(),
                crc_bytes.size()
            );

            if (
                block_hasher.final() !=
                stored_block_hash
            ) {
                throw std::runtime_error(
                    "Invalid RBN3CORE block hash"
                );
            }

            expected_prev = stored_block_hash;
            tip_hash = to_hex(stored_block_hash);

            if (i < 64) {
                if (!modalities.empty()) {
                    modalities += ',';
                }

                modalities += rbn3_modality_name(modality);
            } else if (i == 64) {
                modalities += ",...";
            }
        }

        if (pos != bytes.size()) {
            throw std::runtime_error(
                "Unexpected trailing RBN3CORE data"
            );
        }

        RbnDocument document;
        document.profile = "RBN3CORE";
        document.version = version;
        document.sections = "vault_blocks";
        document.blocks =
            static_cast<std::size_t>(total_blocks);
        document.modalities = modalities;
        document.tip_hash = tip_hash;
        document.valid = true;
        return document;
    }
};

std::string json_escape(const std::string& value);

void print_manifest_json(const RbnDocument& document) {
    std::ostringstream out;

    out
        << "{\"profile\":\"" << json_escape(document.profile)
        << "\",\"version\":" << document.version
        << ",\"sections\":\"" << json_escape(document.sections)
        << '\"';

    if (document.router) {
        out
            << ",\"features\":" << document.router->feature_count()
            << ",\"nonzero_weights\":"
            << document.router->nonzero_weights();
    } else {
        out
            << ",\"blocks\":" << document.blocks
            << ",\"modalities\":\""
            << json_escape(document.modalities)
            << "\",\"tip_hash\":\""
            << json_escape(document.tip_hash) << '\"';
    }

    out
        << ",\"valid\":"
        << (document.valid ? "true" : "false")
        << '}';

    std::cout << out.str() << '\n';
}

void print_manifest(const RbnDocument& document) {
    std::cout
        << "PROFILE=" << document.profile << '\n'
        << "VERSION=" << document.version << '\n'
        << "SECTIONS=" << document.sections << '\n';

    if (document.router) {
        std::cout
            << "FEATURES="
            << document.router->feature_count() << '\n'
            << "NONZERO_WEIGHTS="
            << document.router->nonzero_weights() << '\n';
    } else {
        std::cout
            << "BLOCKS=" << document.blocks << '\n'
            << "MODALITIES=" << document.modalities << '\n'
            << "TIP_HASH=" << document.tip_hash << '\n';
    }

    std::cout
        << "VALID=" << (document.valid ? 1 : 0) << '\n';
}

struct FuzzResult {
    std::size_t mutations = 0;
    std::size_t accepted = 0;
    std::size_t rejected = 0;
};

FuzzResult fuzz_rbn_bytes(
    const std::vector<std::uint8_t>& original
) {
    if (original.empty()) {
        throw std::runtime_error(
            "Cannot fuzz empty input"
        );
    }

    if (original.size() > 4096) {
        throw std::runtime_error(
            "Fuzz input too large"
        );
    }

    FuzzResult result;

    const auto check = [&](
        const std::vector<std::uint8_t>& bytes
    ) {
        ++result.mutations;

        try {
            const auto document =
                RbnReader::read_bytes(bytes);

            if (!document.valid) {
                throw std::runtime_error(
                    "Invalid manifest"
                );
            }

            ++result.accepted;
        } catch (const std::exception&) {
            ++result.rejected;
        }
    };

    for (
        std::size_t length = 0;
        length < original.size();
        ++length
    ) {
        check(
            std::vector<std::uint8_t>(
                original.begin(),
                original.begin() +
                    static_cast<std::ptrdiff_t>(length)
            )
        );
    }

    for (std::size_t i = 0; i < original.size(); ++i) {
        for (unsigned bit = 0; bit < 8; ++bit) {
            auto mutated = original;
            mutated[i] ^=
                static_cast<std::uint8_t>(1U << bit);
            check(mutated);
        }
    }

    for (std::size_t i = 0; i < original.size(); ++i) {
        auto inserted = original;
        inserted.insert(
            inserted.begin() +
                static_cast<std::ptrdiff_t>(i),
            std::uint8_t{0}
        );
        check(inserted);

        auto deleted = original;
        deleted.erase(
            deleted.begin() +
                static_cast<std::ptrdiff_t>(i)
        );
        check(deleted);
    }

    return result;
}

struct Evaluation {
    std::size_t total = 0;
    std::size_t correct = 0;
    std::size_t incorrect = 0;
    std::size_t unknown = 0;
};

Evaluation evaluate(
    const Router& router,
    const std::vector<Example>& examples,
    bool fuzzy = false,
    bool synonyms = false
) {
    Evaluation result;

    for (const auto& example : examples) {
        ++result.total;

        const auto decision =
            router.predict_opt_in(
                example.instruction,
                fuzzy,
                synonyms
            );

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

std::string evaluation_json(
    const Evaluation& evaluation,
    bool fuzzy,
    bool synonyms
) {
    const double accuracy =
        evaluation.total != 0
            ? static_cast<double>(evaluation.correct) /
                static_cast<double>(evaluation.total)
            : 0.0;

    const double coverage =
        evaluation.total != 0
            ? static_cast<double>(
                evaluation.total - evaluation.unknown
            ) /
                static_cast<double>(evaluation.total)
            : 0.0;

    std::ostringstream json;
    json
        << "{\"total\":" << evaluation.total
        << ",\"correct\":" << evaluation.correct
        << ",\"incorrect\":" << evaluation.incorrect
        << ",\"unknown\":" << evaluation.unknown
        << ",\"accuracy\":" << accuracy
        << ",\"coverage\":" << coverage
        << ",\"fuzzy\":" << (fuzzy ? "true" : "false")
        << ",\"synonyms\":" << (synonyms ? "true" : "false")
        << '}';
    return json.str();
}

void print_evaluation_json(
    const Evaluation& evaluation,
    bool fuzzy,
    bool synonyms
) {
    std::cout << evaluation_json(evaluation, fuzzy, synonyms) << '\n';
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

VaultSummary derive_vault_link(
    const std::string& index_path,
    const std::string& train_path,
    const std::string& validation_path,
    const std::string& output_path,
    const std::string& expert
) {
    const VaultSummary current = load_vault(index_path);
    expert_id(expert);

    const std::filesystem::path index_file(index_path);
    const std::filesystem::path base_dir =
        index_file.parent_path().empty()
            ? std::filesystem::path(".")
            : index_file.parent_path();
    const std::filesystem::path canonical_base =
        std::filesystem::weakly_canonical(base_dir);
    const std::filesystem::path canonical_output =
        std::filesystem::weakly_canonical(
            std::filesystem::path(output_path)
        );
    const std::filesystem::path relative =
        canonical_output.lexically_relative(canonical_base);

    if (
        relative.empty() ||
        relative.is_absolute() ||
        *relative.begin() == ".."
    ) {
        throw std::runtime_error(
            "Model must be inside vault directory: " + output_path
        );
    }

    const std::string relative_text = relative.generic_string();

    if (relative_text == current.base) {
        throw std::runtime_error(
            "BASE cannot become a LINK: " + relative_text
        );
    }

    for (const auto& link : current.links) {
        if (link.path == relative_text) {
            throw std::runtime_error(
                "Duplicate LINK entry: " + relative_text
            );
        }
    }

    const auto training = load_examples(train_path);
    const auto validation = load_examples(validation_path);
    validate_holdout(training, validation);

    Router candidate = Router::load(
        (canonical_base / std::filesystem::path(current.base)).string()
    );
    candidate.train(training, false, nullptr);

    const auto evaluation = evaluate(candidate, validation);

    if (evaluation.correct != evaluation.total) {
        throw std::runtime_error("CANDIDATE_REJECTED");
    }

    candidate.save(canonical_output.string());

    const auto reloaded = Router::load(canonical_output.string());

    if (!(candidate == reloaded)) {
        throw std::runtime_error(
            "Saved model failed round-trip"
        );
    }

    return add_vault_link(
        index_path,
        canonical_output.string(),
        expert
    );
}

void infer_input(
    const Router& router,
    const std::string& instruction,
    const ParsedInput& input,
    int decimals = 0,
    bool fuzzy = false,
    bool synonyms = false
) {
    const auto decision =
        router.predict_opt_in(instruction, fuzzy, synonyms);

    if (!decision.known) {
        std::cout << "UNKNOWN\n";
        return;
    }

    const Expert expert =
        static_cast<Expert>(decision.expert);

    std::cout
        << "EXPERT="
        << EXPERT_NAMES[decision.expert]
        << " RESULT="
        << format_input_result(expert, input, decimals)
        << " ROUTER_MARGIN="
        << decision.margin
        << '\n';
}

void infer(
    const Router& router,
    const std::string& instruction,
    const Values& values,
    int decimals = 0,
    bool fuzzy = false,
    bool synonyms = false
) {
    ParsedInput input;
    input.values = values;
    infer_input(router, instruction, input, decimals, fuzzy, synonyms);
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

    require(
        execute(Expert::Mode, values) == 0,
        "MODE without unique mode"
    );

    require(
        execute(Expert::Mode, Values({2, 2, 3})) == 2,
        "MODE unique"
    );

    require(
        execute(Expert::Diff, Values({9, 4})) == 5,
        "DIFF"
    );

    require(
        execute(Expert::Diff, Values({4, 9})) == -5,
        "DIFF negative"
    );

    require(
        execute(Expert::Percent, Values({1, 4})) == 25,
        "PERCENT exact"
    );

    require(
        execute(Expert::Percent, Values({2, 3})) == 67,
        "PERCENT rounding"
    );

    require(
        execute(Expert::Percent, Values({-1, 4})) == -25,
        "PERCENT negative"
    );

    require(
        execute(Expert::Rank, Values({30, 10, 20, 40})) == 2,
        "RANK"
    );

    require(
        execute(Expert::Rank, Values({10, 10, 20})) == 0,
        "RANK duplicates"
    );

    require(
        execute_scaled(Expert::Mean, Values({1, 2}), 2) == 150,
        "Scaled MEAN"
    );

    require(
        execute_scaled(Expert::Mean, Values({-1, -2}), 2) == -150,
        "Scaled MEAN negative"
    );

    require(
        execute_scaled(Expert::Median, Values({1, 2}), 1) == 15,
        "Scaled MEDIAN"
    );

    require(
        execute_scaled(Expert::Sum, Values({2, 3}), 2) == 500,
        "Scaled SUM"
    );

    require(
        format_scaled_result(150, 2) == "1.50",
        "Format scaled"
    );

    require(
        format_scaled_result(-150, 2) == "-1.50",
        "Format scaled negative"
    );

    require(
        format_scaled_result(5, 2) == "0.05",
        "Format scaled fraction"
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
        (void)parse_numbers("1000000000001");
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

    const std::string abc = "abc";
    const auto abc_digest = sha256(
        reinterpret_cast<const std::uint8_t*>(abc.data()),
        abc.size()
    );

    require(
        to_hex(abc_digest) ==
            "ba7816bf8f01cfea414140de5dae2223"
            "b00361a396177a9cb410ff61f20015ad",
        "SHA-256 vector"
    );

    const std::string crc_input = "123456789";

    require(
        crc64_xz(
            reinterpret_cast<const std::uint8_t*>(
                crc_input.data()
            ),
            crc_input.size()
        ) == 0x995DC9BBDF1939FAULL,
        "CRC-64/XZ vector"
    );

    const std::string text_model =
        "RB1_ROUTER_LAB_V1\n"
        "jumlahkan SUM 1\n"
        "jumlahkan MAX -1\n"
        "END_RB1\n";

    const std::vector<std::uint8_t> text_bytes(
        text_model.begin(),
        text_model.end()
    );

    const auto text_doc = RbnReader::read_bytes(text_bytes);

    require(
        text_doc.profile == "RB1_ROUTER_LAB_V1" &&
        text_doc.router &&
        text_doc.router->feature_count() == 1 &&
        text_doc.router->nonzero_weights() == 2 &&
        text_doc.valid,
        "Unified text RBN reader"
    );

    const std::string packed_token = "jumlahkan";

    std::vector<std::uint8_t> packed_model = {
        'R', 'B', '1', 'W', '1',
        1, 0, 6,
        static_cast<std::uint8_t>(packed_token.size())
    };

    packed_model.insert(
        packed_model.end(),
        packed_token.begin(),
        packed_token.end()
    );

    packed_model.push_back(
        static_cast<std::uint8_t>(0 | (2 << 3))
    );

    const auto packed_doc =
        RbnReader::read_bytes(packed_model);

    require(
        packed_doc.profile == "RB1W1" &&
        packed_doc.router &&
        packed_doc.router->feature_count() == 1 &&
        packed_doc.router->nonzero_weights() == 2 &&
        packed_doc.valid,
        "Unified RB1W1 reader"
    );

    const auto append_u32 = [](
        std::vector<std::uint8_t>& out,
        std::uint32_t value
    ) {
        for (unsigned i = 0; i < 4; ++i) {
            out.push_back(
                static_cast<std::uint8_t>(
                    value >> (8 * i)
                )
            );
        }
    };

    const auto append_u64 = [](
        std::vector<std::uint8_t>& out,
        std::uint64_t value
    ) {
        for (unsigned i = 0; i < 8; ++i) {
            out.push_back(
                static_cast<std::uint8_t>(
                    value >> (8 * i)
                )
            );
        }
    };

    const std::array<std::uint8_t, 21> genesis_label = {
        'R', 'B', 'N', '3', ' ', 'g', 'e', 'n',
        'e', 's', 'i', 's', ' ', 'v', '1',
        0, 0, 0, 0, 0, 0
    };

    const Sha256Digest genesis = sha256(
        genesis_label.data(),
        genesis_label.size()
    );

    const std::string vault_payload =
        "RBFACT1\nfact: red bean\n";

    const std::vector<std::uint8_t> vault_payload_bytes(
        vault_payload.begin(),
        vault_payload.end()
    );

    const Sha256Digest vault_payload_hash = sha256(
        vault_payload_bytes.data(),
        vault_payload_bytes.size()
    );

    const std::uint64_t vault_payload_crc = crc64_xz(
        vault_payload_bytes.data(),
        vault_payload_bytes.size()
    );

    std::vector<std::uint8_t> metadata;
    append_u64(metadata, 0);
    metadata.push_back(1);
    metadata.push_back(0);
    metadata.push_back(0);
    metadata.push_back(0);
    append_u64(
        metadata,
        static_cast<std::uint64_t>(
            vault_payload_bytes.size()
        )
    );
    metadata.insert(
        metadata.end(),
        genesis.begin(),
        genesis.end()
    );
    metadata.insert(
        metadata.end(),
        vault_payload_hash.begin(),
        vault_payload_hash.end()
    );

    Sha256 block_hasher;
    block_hasher.update(metadata.data(), metadata.size());
    block_hasher.update(
        vault_payload_bytes.data(),
        vault_payload_bytes.size()
    );

    std::array<std::uint8_t, 8> crc_bytes{};

    for (unsigned i = 0; i < 8; ++i) {
        crc_bytes[i] = static_cast<std::uint8_t>(
            vault_payload_crc >> (8 * i)
        );
    }

    block_hasher.update(crc_bytes.data(), crc_bytes.size());

    const Sha256Digest block_hash = block_hasher.final();

    std::vector<std::uint8_t> vault = {
        'R', 'B', 'N', '3', 'C', 'O', 'R', 'E'
    };

    append_u32(vault, 1);
    append_u32(vault, 0);
    append_u64(vault, 0);
    append_u64(vault, 1);
    vault.insert(vault.end(), genesis.begin(), genesis.end());
    vault.insert(vault.end(), metadata.begin(), metadata.end());
    vault.insert(
        vault.end(),
        vault_payload_bytes.begin(),
        vault_payload_bytes.end()
    );
    append_u64(vault, vault_payload_crc);
    vault.insert(
        vault.end(),
        block_hash.begin(),
        block_hash.end()
    );

    const std::array<std::uint8_t, 8> end_block = {
        'E', 'N', 'D', 'B', 'L', 'O', 'C', 'K'
    };

    vault.insert(
        vault.end(),
        end_block.begin(),
        end_block.end()
    );

    const auto vault_doc = RbnReader::read_bytes(vault);

    require(
        vault_doc.profile == "RBN3CORE" &&
        vault_doc.version == 1 &&
        vault_doc.blocks == 1 &&
        vault_doc.modalities == "text" &&
        vault_doc.tip_hash == to_hex(block_hash) &&
        vault_doc.valid,
        "Unified RBN3CORE reader"
    );

    auto tampered_vault = vault;
    tampered_vault[64 + 84] ^= std::uint8_t{1};

    rejected = false;

    try {
        (void)RbnReader::read_bytes(tampered_vault);
    } catch (const std::exception&) {
        rejected = true;
    }

    require(rejected, "RBN3CORE tamper rejection");

    const auto challenge = parse_challenge_line(
        "jumlahkan | 2 3 4 | 9"
    );

    require(
        challenge.tokens.contains("jumlahkan") &&
        challenge.values == Values({2, 3, 4}) &&
        challenge.expected == 9 &&
        !challenge.image &&
        !challenge.expert_label,
        "Challenge parser numeric"
    );

    const auto image_challenge = parse_challenge_line(
        "piksel | P1:3 2 1 1 0 1 1 1 | 5"
    );

    require(
        image_challenge.image &&
        image_challenge.image_rows == Values({2, 3}) &&
        image_challenge.values == Values({2, 3}),
        "Challenge parser PBM"
    );

    const auto labeled_challenge = parse_challenge_line(
        "jumlahkan | 2 3 4 | 9 | EXPERT=SUM"
    );

    require(
        labeled_challenge.expert_label &&
        *labeled_challenge.expert_label ==
            static_cast<std::size_t>(Expert::Sum),
        "Challenge parser label"
    );

    rejected = false;

    try {
        (void)parse_challenge_line(
            "jumlahkan | 2 3 4 | 9 | MAX"
        );
    } catch (const std::exception&) {
        rejected = true;
    }

    require(rejected, "Challenge label mismatch");

    const auto prompt = parse_prompt_line(
        "jumlahkan | 2 3 4"
    );

    require(
        prompt.tokens.contains("jumlahkan") &&
        prompt.values == Values({2, 3, 4}),
        "Prompt parser"
    );

    rejected = false;

    try {
        (void)parse_prompt_line("no separator");
    } catch (const std::exception&) {
        rejected = true;
    }

    require(rejected, "Prompt separator rejection");

    const auto text_fuzz = fuzz_rbn_bytes(text_bytes);

    require(
        text_fuzz.mutations > 0 &&
        text_fuzz.accepted + text_fuzz.rejected ==
            text_fuzz.mutations,
        "Text RBN fuzz"
    );

    const auto packed_fuzz = fuzz_rbn_bytes(packed_model);

    require(
        packed_fuzz.mutations > 0 &&
        packed_fuzz.accepted + packed_fuzz.rejected ==
            packed_fuzz.mutations,
        "RB1W1 fuzz"
    );

    const auto vault_fuzz = fuzz_rbn_bytes(vault);

    require(
        vault_fuzz.mutations > 0 &&
        vault_fuzz.accepted + vault_fuzz.rejected ==
            vault_fuzz.mutations,
        "RBN3CORE fuzz"
    );

    require(
        router.uses_popcount(),
        "Popcount index for 1-bit router"
    );

    for (
        const char* query : {
            "jumlahkan",
            "terbesar",
            "tolong jumlahkan",
            "jangan jumlahkan",
            "energi jumlahkan"
        }
    ) {
        require(
            router.scores_loop_of(query) ==
                router.scores_popcount_of(query),
            "Popcount scores"
        );

        const auto packed_decision = router.predict(query);
        const auto loop_decision = router.predict_loop(query);

        require(
            packed_decision.known == loop_decision.known &&
            packed_decision.expert == loop_decision.expert &&
            packed_decision.margin == loop_decision.margin,
            "Popcount decisions"
        );
    }

    const auto lut = synthesize_lut(router);

    require(
        lut.features == 2 &&
        lut.states == 4 &&
        lut.equivalent,
        "LUT synthesis"
    );

    std::cout << "SELFTEST PASS\n";
}

std::string json_escape(const std::string& value) {
    std::string out;

    for (char c : value) {
        switch (c) {
            case '"': out += "\\\""; break;
            case '\\': out += "\\\\"; break;
            case '\n': out += "\\n"; break;
            case '\r': out += "\\r"; break;
            case '\t': out += "\\t"; break;
            default: {
                const unsigned char byte =
                    static_cast<unsigned char>(c);

                if (byte < 0x20) {
                    char buffer[8];
                    std::snprintf(
                        buffer,
                        sizeof(buffer),
                        "\\u%04x",
                        byte
                    );
                    out += buffer;
                } else {
                    out += c;
                }
            }
        }
    }

    return out;
}

std::string explanation_json(
    const Router::Explanation& explanation
) {
    std::ostringstream json;
    json << "{\"tokens\":[";

    for (std::size_t i = 0; i < explanation.tokens.size(); ++i) {
        if (i > 0) {
            json << ',';
        }

        const auto& token = explanation.tokens[i];

        json
            << "{\"token\":\"" << json_escape(token.raw)
            << "\",\"normalized\":\"" << json_escape(token.normalized)
            << "\",\"feature\":\"" << json_escape(token.feature)
            << "\"}";
    }

    json << "],\"features\":[";

    bool first = true;

    for (const auto& feature : explanation.features) {
        if (!first) {
            json << ',';
        }

        json << '"' << json_escape(feature) << '"';
        first = false;
    }

    json << "],\"scores\":{";

    for (std::size_t i = 0; i < EXPERT_COUNT; ++i) {
        if (i > 0) {
            json << ',';
        }

        json
            << '"' << EXPERT_NAMES[i] << "\":"
            << explanation.scores[i];
    }

    json << "},\"expert\":\"";

    if (explanation.decision.known) {
        json << EXPERT_NAMES[explanation.decision.expert];
    }

    json
        << "\",\"margin\":"
        << (explanation.decision.known ? explanation.decision.margin : 0)
        << ",\"known\":"
        << (explanation.decision.known ? "true" : "false")
        << '}';

    return json.str();
}

constexpr std::size_t MAX_HTTP_BODY = 1024 * 1024;

bool http_keep_alive_requested = false;
std::string http_request_id;
std::string http_keep_alive_header;
std::string http_request_method;
std::string http_request_path;
int http_response_status = 0;

struct HttpServerStats {
    std::chrono::steady_clock::time_point started_at =
        std::chrono::steady_clock::now();
    std::uint64_t requests_total = 0;
    std::map<int, std::uint64_t> requests_by_status;
    std::uint64_t bytes_sent_total = 0;
    std::uint64_t keep_alive_connections = 0;
};

HttpServerStats http_server_stats;

bool http_request_id_valid(const std::string& value) {
    if (value.empty() || value.size() > 64) {
        return false;
    }

    for (const char c : value) {
        const bool allowed =
            (c >= 'a' && c <= 'z') ||
            (c >= 'A' && c <= 'Z') ||
            (c >= '0' && c <= '9') ||
            c == '-' ||
            c == '_' ||
            c == '.';

        if (!allowed) {
            return false;
        }
    }

    return true;
}

std::string http_response(
    int status,
    const char* reason,
    const std::string& body
) {
    http_response_status = status;

    std::ostringstream out;

    out
        << "HTTP/1.1 " << status << ' ' << reason << "\r\n"
        << "Content-Type: application/json\r\n"
        << "Content-Length: " << body.size() << "\r\n"
        << "Connection: "
        << (http_keep_alive_requested ? "keep-alive" : "close")
        << "\r\n";

    if (http_keep_alive_requested && !http_keep_alive_header.empty()) {
        out << "Keep-Alive: " << http_keep_alive_header << "\r\n";
    }

    if (!http_request_id.empty()) {
        out << "X-Request-Id: " << http_request_id << "\r\n";
    }

    out
        << "\r\n"
        << body;

    return out.str();
}

std::string http_error(int status, const char* reason, const std::string& message) {
    return http_response(
        status,
        reason,
        "{\"error\":{\"message\":\"" +
            json_escape(message) +
            "\",\"type\":\"invalid_request_error\"}}"
    );
}

std::size_t json_skip_ws(
    const std::string& text,
    std::size_t pos
) {
    while (
        pos < text.size() &&
        (
            text[pos] == ' ' ||
            text[pos] == '\n' ||
            text[pos] == '\r' ||
            text[pos] == '\t'
        )
    ) {
        ++pos;
    }

    return pos;
}

bool parse_json_string(
    const std::string& text,
    std::size_t& pos,
    std::string& out
) {
    if (pos >= text.size() || text[pos] != '"') {
        return false;
    }

    ++pos;
    out.clear();

    while (pos < text.size()) {
        const char c = text[pos++];

        if (c == '"') {
            return true;
        }

        if (c != '\\') {
            out.push_back(c);
            continue;
        }

        if (pos >= text.size()) {
            return false;
        }

        const char escape = text[pos++];

        switch (escape) {
            case '"': out.push_back('"'); break;
            case '\\': out.push_back('\\'); break;
            case '/': out.push_back('/'); break;
            case 'b': out.push_back('\b'); break;
            case 'f': out.push_back('\f'); break;
            case 'n': out.push_back('\n'); break;
            case 'r': out.push_back('\r'); break;
            case 't': out.push_back('\t'); break;
            case 'u': {
                if (pos + 4 > text.size()) {
                    return false;
                }

                unsigned code = 0;

                for (int i = 0; i < 4; ++i) {
                    const char digit = text[pos++];
                    code <<= 4;

                    if (digit >= '0' && digit <= '9') {
                        code |= static_cast<unsigned>(digit - '0');
                    } else if (digit >= 'a' && digit <= 'f') {
                        code |= static_cast<unsigned>(digit - 'a' + 10);
                    } else if (digit >= 'A' && digit <= 'F') {
                        code |= static_cast<unsigned>(digit - 'A' + 10);
                    } else {
                        return false;
                    }
                }

                out.push_back(
                    code <= 0x7F
                        ? static_cast<char>(code)
                        : '?'
                );
                break;
            }
            default:
                return false;
        }
    }

    return false;
}

bool json_string_field(
    const std::string& body,
    std::size_t start,
    const std::string& key,
    std::string& value,
    std::size_t& end_pos
) {
    const std::string needle = "\"" + key + "\"";
    const std::size_t at = body.find(needle, start);

    if (at == std::string::npos) {
        return false;
    }

    std::size_t pos = json_skip_ws(body, at + needle.size());

    if (pos >= body.size() || body[pos] != ':') {
        return false;
    }

    pos = json_skip_ws(body, pos + 1);

    if (!parse_json_string(body, pos, value)) {
        return false;
    }

    end_pos = pos;
    return true;
}

bool json_integer_field(
    const std::string& body,
    const std::string& key,
    Integer& value
) {
    const std::string needle = "\"" + key + "\"";
    const std::size_t at = body.find(needle);

    if (at == std::string::npos) {
        return false;
    }

    std::size_t pos = json_skip_ws(body, at + needle.size());

    if (pos >= body.size() || body[pos] != ':') {
        return false;
    }

    pos = json_skip_ws(body, pos + 1);

    const char* begin = body.data() + pos;
    const char* end = body.data() + body.size();
    const auto result = std::from_chars(begin, end, value);

    if (result.ec != std::errc{} || result.ptr == begin) {
        return false;
    }

    return true;
}

bool json_bool_field(
    const std::string& body,
    const std::string& key,
    bool& value
) {
    const std::string needle = "\"" + key + "\"";
    const std::size_t at = body.find(needle);

    if (at == std::string::npos) {
        return false;
    }

    std::size_t pos = json_skip_ws(body, at + needle.size());

    if (pos >= body.size() || body[pos] != ':') {
        return false;
    }

    pos = json_skip_ws(body, pos + 1);

    if (body.compare(pos, 4, "true") == 0) {
        value = true;
        return true;
    }

    if (body.compare(pos, 5, "false") == 0) {
        value = false;
        return true;
    }

    return false;
}

bool json_raw_field(
    const std::string& body,
    const std::string& key,
    std::string& value,
    bool& present
) {
    present = false;

    const std::string needle = "\"" + key + "\"";
    const std::size_t at = body.find(needle);

    if (at == std::string::npos) {
        return false;
    }

    std::size_t pos = json_skip_ws(body, at + needle.size());

    if (pos >= body.size() || body[pos] != ':') {
        return false;
    }

    pos = json_skip_ws(body, pos + 1);
    present = true;

    if (pos >= body.size()) {
        return false;
    }

    if (body[pos] == '"') {
        return parse_json_string(body, pos, value);
    }

    std::size_t end = pos;

    while (end < body.size()) {
        const char c = body[end];

        if (
            c == ',' || c == '}' || c == ']' ||
            c == ' ' || c == '\t' || c == '\r' || c == '\n'
        ) {
            break;
        }

        ++end;
    }

    if (end == pos) {
        return false;
    }

    value = body.substr(pos, end - pos);
    return true;
}

bool extract_last_user_content(
    const std::string& body,
    std::string& content
) {
    const std::string key = "\"messages\"";
    const std::size_t at = body.find(key);

    if (at == std::string::npos) {
        return false;
    }

    std::size_t pos = json_skip_ws(body, at + key.size());

    if (pos >= body.size() || body[pos] != ':') {
        return false;
    }

    pos = json_skip_ws(body, pos + 1);

    if (pos >= body.size() || body[pos] != '[') {
        return false;
    }

    ++pos;
    bool found = false;

    while (pos < body.size()) {
        std::string role;
        std::string value;
        std::size_t after_role = 0;
        std::size_t after_content = 0;

        if (!json_string_field(body, pos, "role", role, after_role)) {
            break;
        }

        if (!json_string_field(body, after_role, "content", value, after_content)) {
            break;
        }

        if (role == "user") {
            content = value;
            found = true;
        }

        pos = after_content;
    }

    return found;
}

bool split_chat_prompt(
    const std::string& content,
    std::string& instruction,
    ParsedInput& input,
    int decimals = 0
) {
    const auto bar = content.find('|');

    if (bar != std::string::npos) {
        instruction = trim(content.substr(0, bar));
        input = parse_input_numbers(
            trim(content.substr(bar + 1)),
            decimals
        );
        return true;
    }

    std::istringstream stream(content);
    std::vector<std::string> tokens;
    std::string token;

    while (stream >> token) {
        tokens.push_back(token);
    }

    std::size_t first_number = tokens.size();

    while (
        first_number > 0 &&
        is_number_token(tokens[first_number - 1])
    ) {
        --first_number;
    }

    if (
        first_number == tokens.size() ||
        first_number == 0
    ) {
        return false;
    }

    instruction.clear();

    for (std::size_t i = 0; i < first_number; ++i) {
        if (i > 0) {
            instruction += ' ';
        }

        instruction += tokens[i];
    }

    std::string payload;

    for (std::size_t i = first_number; i < tokens.size(); ++i) {
        if (i > first_number) {
            payload += ' ';
        }

        payload += tokens[i];
    }

    input = parse_input_numbers(payload, decimals);
    return true;
}

bool json_stream_requested(const std::string& body) {
    const std::string key = "\"stream\"";
    const std::size_t at = body.find(key);

    if (at == std::string::npos) {
        return false;
    }

    std::size_t pos = json_skip_ws(body, at + key.size());

    if (pos >= body.size() || body[pos] != ':') {
        return false;
    }

    pos = json_skip_ws(body, pos + 1);

    return body.compare(pos, 4, "true") == 0;
}

std::string http_sse_response(const std::string& body) {
    http_keep_alive_requested = false;

    std::ostringstream out;

    out
        << "HTTP/1.1 200 OK\r\n"
        << "Content-Type: text/event-stream\r\n"
        << "Cache-Control: no-cache\r\n"
        << "Content-Length: " << body.size() << "\r\n"
        << "Connection: close\r\n"
        << "\r\n"
        << body;

    return out.str();
}

std::string format_sentence(
    Expert expert,
    const Values& values,
    const std::string& result_text,
    int value_decimals = 0
) {
    std::ostringstream list;

    for (std::size_t i = 0; i < values.size(); ++i) {
        if (i != 0) {
            list << ", ";
        }

        list << display_value(values[i], value_decimals);
    }

    const std::string data = list.str();

    switch (expert) {
        case Expert::Sum: {
            std::ostringstream sum;

            for (std::size_t i = 0; i < values.size(); ++i) {
                if (i != 0) {
                    sum << '+';
                }

                sum << display_value(values[i], value_decimals);
            }

            return "jumlah " + sum.str() +
                " adalah " + result_text;
        }

        case Expert::Min:
            return "nilai terkecil dari " + data +
                " adalah " + result_text;

        case Expert::Max:
            return "nilai terbesar dari " + data +
                " adalah " + result_text;

        case Expert::Count:
            return "banyaknya data " + data +
                " adalah " + result_text;

        case Expert::Range:
            return "rentang data " + data +
                " adalah " + result_text;

        case Expert::SquareSum:
            return "jumlah kuadrat data " + data +
                " adalah " + result_text;

        case Expert::Product: {
            std::ostringstream product;

            for (std::size_t i = 0; i < values.size(); ++i) {
                if (i != 0) {
                    product << 'x';
                }

                product << display_value(values[i], value_decimals);
            }

            return "hasil kali " + product.str() +
                " adalah " + result_text;
        }

        case Expert::Mean:
            return "rata-rata data " + data +
                " adalah " + result_text;

        case Expert::Median:
            return "median data " + data +
                " adalah " + result_text;

        case Expert::Gcd:
            return "FPB data " + data +
                " adalah " + result_text;

        case Expert::Lcm:
            return "KPK data " + data +
                " adalah " + result_text;

        case Expert::Mode:
            return "modus data " + data +
                " adalah " + result_text;

        case Expert::Diff:
            return "selisih " +
                display_value(values[0], value_decimals) +
                " - " +
                display_value(values[1], value_decimals) +
                " adalah " + result_text;

        case Expert::Percent:
            return "persentase " +
                display_value(values[0], value_decimals) +
                " dari " +
                display_value(values[1], value_decimals) +
                " adalah " + result_text + "%";

        case Expert::Rank:
            return "peringkat " +
                display_value(values[0], value_decimals) +
                " pada data " + data +
                " adalah " + result_text;
    }

    throw std::runtime_error("Unknown expert");
}

std::string format_sentence_field(
    const Router& router,
    const std::string& instruction,
    const ParsedInput& input,
    int decimals = 0,
    bool fuzzy = false,
    bool synonyms = false,
    RoundMode mode = RoundMode::HalfUp
) {
    const auto decision =
        router.predict_opt_in(instruction, fuzzy, synonyms);

    if (!decision.known) {
        return "UNKNOWN";
    }

    const Expert expert =
        static_cast<Expert>(decision.expert);

    return format_sentence(
        expert,
        input.values,
        format_input_result(expert, input, decimals, mode),
        input.has_decimal ? decimals : 0
    );
}

std::string format_answer(
    const Router& router,
    const std::string& instruction,
    const ParsedInput& input,
    int decimals = 0,
    bool fuzzy = false,
    bool synonyms = false,
    RoundMode mode = RoundMode::HalfUp
) {
    const auto decision =
        router.predict_opt_in(instruction, fuzzy, synonyms);

    if (!decision.known) {
        return "UNKNOWN";
    }

    const Expert expert =
        static_cast<Expert>(decision.expert);

    std::ostringstream out;
    out
        << "EXPERT="
        << EXPERT_NAMES[decision.expert]
        << " RESULT="
        << format_input_result(expert, input, decimals, mode)
        << " ROUTER_MARGIN="
        << decision.margin;

    return out.str();
}

struct VaultAnswer {
    bool known = false;
    std::string source;
    std::string expert;
    std::string result;
    std::string answer;
    std::string sentence;
    long long margin = 0;
};

VaultAnswer vault_ask(
    const std::string& index_path,
    const std::string& instruction,
    const ParsedInput& input,
    int decimals,
    bool fuzzy,
    bool synonyms,
    RoundMode round_mode = RoundMode::HalfUp
) {
    const VaultSummary summary = load_vault(index_path);
    const std::filesystem::path index_file(index_path);
    const std::filesystem::path base_dir =
        index_file.parent_path().empty()
            ? std::filesystem::path(".")
            : index_file.parent_path();

    std::vector<std::pair<std::string, Router>> candidates;
    candidates.emplace_back(
        summary.base,
        Router::load((base_dir / summary.base).string())
    );

    for (const auto& link : summary.links) {
        candidates.emplace_back(
            link.path,
            Router::load((base_dir / link.path).string())
        );
    }

    VaultAnswer best;

    for (const auto& [source, router] : candidates) {
        const auto decision =
            router.predict_opt_in(instruction, fuzzy, synonyms);

        if (!decision.known) {
            continue;
        }

        if (best.known && decision.margin <= best.margin) {
            continue;
        }

        const Expert expert =
            static_cast<Expert>(decision.expert);
        best.known = true;
        best.source = source;
        best.expert = EXPERT_NAMES[decision.expert];
        best.result = format_input_result(
            expert,
            input,
            decimals,
            round_mode
        );
        best.margin = decision.margin;
        best.answer = format_answer(
            router,
            instruction,
            input,
            decimals,
            fuzzy,
            synonyms,
            round_mode
        );
        best.sentence = format_sentence_field(
            router,
            instruction,
            input,
            decimals,
            fuzzy,
            synonyms,
            round_mode
        );
    }

    return best;
}

struct VaultRecordResult {
    std::string instruction;
    std::string numbers;
    std::string expert;
    std::string result;
    std::string source;
    std::string file;
    bool appended = false;
};

std::vector<VaultRecordResult> record_vault_facts(
    const std::string& index_path,
    const std::string& facts_path,
    const std::vector<std::pair<std::string, std::string>>& queries
) {
    load_vault(index_path);

    const std::filesystem::path index_file(index_path);
    const std::filesystem::path base_dir =
        index_file.parent_path().empty()
            ? std::filesystem::path(".")
            : index_file.parent_path();
    const std::filesystem::path canonical_base =
        std::filesystem::weakly_canonical(base_dir);
    std::filesystem::path requested_facts(facts_path);

    if (requested_facts.is_relative()) {
        requested_facts = base_dir / requested_facts;
    }

    const std::filesystem::path canonical_facts =
        std::filesystem::weakly_canonical(requested_facts);
    const std::filesystem::path relative =
        canonical_facts.lexically_relative(canonical_base);

    if (
        relative.empty() ||
        relative.is_absolute() ||
        *relative.begin() == ".."
    ) {
        throw std::runtime_error(
            "Facts file must be inside vault directory: " + facts_path
        );
    }

    std::string content;
    {
        std::ifstream existing(canonical_facts);

        if (existing) {
            content.assign(
                (std::istreambuf_iterator<char>(existing)),
                std::istreambuf_iterator<char>()
            );
        }
    }

    std::map<std::pair<std::string, std::string>, std::string>
        known_facts;
    {
        std::istringstream lines(content);
        std::string line;

        while (std::getline(lines, line)) {
            if (!line.empty() && line.back() == '\r') {
                line.pop_back();
            }

            const std::string trimmed = trim(line);

            if (trimmed.empty() || trimmed[0] == '#') {
                continue;
            }

            const auto first = trimmed.find('|');

            if (first == std::string::npos) {
                continue;
            }

            const auto second = trimmed.find('|', first + 1);

            if (second == std::string::npos) {
                continue;
            }

            known_facts[{
                trim(trimmed.substr(0, first)),
                trim(trimmed.substr(first + 1, second - first - 1))
            }] = trim(trimmed.substr(second + 1));
        }
    }

    std::vector<VaultRecordResult> results;
    std::vector<std::string> new_lines;

    for (const auto& [instruction, numbers] : queries) {
        const ParsedInput input = parse_input_numbers(numbers, 0);
        const VaultAnswer answer = vault_ask(
            index_path,
            instruction,
            input,
            0,
            false,
            false
        );

        if (!answer.known) {
            throw std::runtime_error(
                "Cannot record unknown instruction: " + instruction
            );
        }

        const std::string trimmed_instruction = trim(instruction);
        const std::string trimmed_numbers = trim(numbers);
        const std::pair<std::string, std::string> key{
            trimmed_instruction,
            trimmed_numbers
        };

        bool appended = true;
        const auto existing = known_facts.find(key);

        if (existing != known_facts.end()) {
            if (existing->second != answer.result) {
                throw std::runtime_error(
                    "Conflicting fact for " + trimmed_instruction +
                    " | " + trimmed_numbers
                );
            }

            appended = false;
        } else {
            known_facts[key] = answer.result;
            new_lines.push_back(
                trimmed_instruction + " | " + trimmed_numbers + " | " +
                answer.result
            );
        }

        results.push_back(
            VaultRecordResult{
                trimmed_instruction,
                trimmed_numbers,
                answer.expert,
                answer.result,
                answer.source,
                relative.generic_string(),
                appended
            }
        );
    }

    if (!new_lines.empty()) {
        if (!content.empty() && content.back() != '\n') {
            content.push_back('\n');
        }

        for (const auto& line : new_lines) {
            content += line + "\n";
        }

        const std::filesystem::path temp_file =
            canonical_facts.string() + ".tmp";

        {
            std::ofstream output(
                temp_file,
                std::ios::binary | std::ios::trunc
            );

            if (!output) {
                throw std::runtime_error(
                    "Cannot write facts file: " + facts_path
                );
            }

            output << content;

            if (!output) {
                std::error_code remove_error;
                std::filesystem::remove(temp_file, remove_error);
                throw std::runtime_error(
                    "Cannot write facts file: " + facts_path
                );
            }
        }

        std::error_code rename_error;
        std::filesystem::rename(temp_file, canonical_facts, rename_error);

        if (rename_error) {
            std::error_code remove_error;
            std::filesystem::remove(temp_file, remove_error);
            throw std::runtime_error(
                "Cannot replace facts file: " + facts_path
            );
        }
    }

    return results;
}

VaultRecordResult record_vault_fact(
    const std::string& index_path,
    const std::string& facts_path,
    const std::string& instruction,
    const std::string& numbers
) {
    const auto results = record_vault_facts(
        index_path,
        facts_path,
        {{instruction, numbers}}
    );
    return results.front();
}

struct VaultFactInspection {
    std::string instruction;
    std::string numbers;
    std::string expected;
    std::string result;
    std::string expert;
    std::string status;
};

std::vector<VaultFactInspection> inspect_vault_facts(
    const std::string& index_path,
    const std::string& facts_path
) {
    load_vault(index_path);

    const std::filesystem::path index_file(index_path);
    const std::filesystem::path base_dir =
        index_file.parent_path().empty()
            ? std::filesystem::path(".")
            : index_file.parent_path();
    const std::filesystem::path canonical_base =
        std::filesystem::weakly_canonical(base_dir);
    std::filesystem::path requested(facts_path);

    if (requested.is_relative()) {
        requested = base_dir / requested;
    }

    const std::filesystem::path canonical_facts =
        std::filesystem::weakly_canonical(requested);
    const std::filesystem::path relative =
        canonical_facts.lexically_relative(canonical_base);

    if (
        relative.empty() ||
        relative.is_absolute() ||
        *relative.begin() == ".."
    ) {
        throw std::runtime_error(
            "Facts file must be inside vault directory: " + facts_path
        );
    }

    std::ifstream input(canonical_facts);

    if (!input) {
        throw std::runtime_error(
            "Cannot read facts file: " + facts_path
        );
    }

    std::vector<VaultFactInspection> results;
    std::string line;

    while (std::getline(input, line)) {
        if (!line.empty() && line.back() == '\r') {
            line.pop_back();
        }

        const std::string trimmed = trim(line);

        if (trimmed.empty() || trimmed[0] == '#') {
            continue;
        }

        const auto first = trimmed.find('|');
        const auto second =
            first == std::string::npos
                ? std::string::npos
                : trimmed.find('|', first + 1);

        if (first == std::string::npos || second == std::string::npos) {
            results.push_back(
                VaultFactInspection{trimmed, "", "", "", "", "INVALID"}
            );
            continue;
        }

        const std::string instruction = trim(trimmed.substr(0, first));
        const std::string numbers =
            trim(trimmed.substr(first + 1, second - first - 1));
        const std::string expected = trim(trimmed.substr(second + 1));

        if (
            instruction.empty() ||
            numbers.empty() ||
            expected.empty()
        ) {
            results.push_back(
                VaultFactInspection{
                    instruction, numbers, expected, "", "", "INVALID"
                }
            );
            continue;
        }

        try {
            const ParsedInput parsed = parse_input_numbers(numbers, 0);
            const VaultAnswer answer = vault_ask(
                index_path,
                instruction,
                parsed,
                0,
                false,
                false
            );
            std::string status = "UNKNOWN";

            if (answer.known) {
                status = answer.result == expected ? "OK" : "CONFLICT";
            }

            results.push_back(
                VaultFactInspection{
                    instruction,
                    numbers,
                    expected,
                    answer.result,
                    answer.expert,
                    status
                }
            );
        } catch (const std::exception&) {
            results.push_back(
                VaultFactInspection{
                    instruction, numbers, expected, "", "", "INVALID"
                }
            );
        }
    }

    return results;
}

struct VaultCompactResult {
    std::string file;
    std::string source;
    std::size_t before;
    std::size_t after;
    std::size_t removed;
};

VaultCompactResult compact_vault_facts(
    const std::string& index_path,
    const std::string& facts_path,
    bool check_only = false,
    const std::string& out_path = std::string()
) {
    load_vault(index_path);

    const std::filesystem::path index_file(index_path);
    const std::filesystem::path base_dir =
        index_file.parent_path().empty()
            ? std::filesystem::path(".")
            : index_file.parent_path();
    const std::filesystem::path canonical_base =
        std::filesystem::weakly_canonical(base_dir);
    std::filesystem::path requested(facts_path);

    if (requested.is_relative()) {
        requested = base_dir / requested;
    }

    const std::filesystem::path canonical_facts =
        std::filesystem::weakly_canonical(requested);
    const std::filesystem::path relative =
        canonical_facts.lexically_relative(canonical_base);

    if (
        relative.empty() ||
        relative.is_absolute() ||
        *relative.begin() == ".."
    ) {
        throw std::runtime_error(
            "Facts file must be inside vault directory: " + facts_path
        );
    }

    std::filesystem::path canonical_output = canonical_facts;
    std::filesystem::path output_relative = relative;

    if (!out_path.empty()) {
        std::filesystem::path requested_out(out_path);

        if (requested_out.is_relative()) {
            requested_out = base_dir / requested_out;
        }

        canonical_output = std::filesystem::weakly_canonical(requested_out);
        output_relative =
            canonical_output.lexically_relative(canonical_base);

        if (
            output_relative.empty() ||
            output_relative.is_absolute() ||
            *output_relative.begin() == ".."
        ) {
            throw std::runtime_error(
                "Output file must be inside vault directory: " + out_path
            );
        }
    }

    std::ifstream input(canonical_facts);

    if (!input) {
        throw std::runtime_error(
            "Cannot read facts file: " + facts_path
        );
    }

    std::vector<std::string> output_lines;
    std::set<std::string> seen;
    std::size_t before = 0;
    std::size_t after = 0;
    std::size_t removed = 0;
    std::string line;

    while (std::getline(input, line)) {
        if (!line.empty() && line.back() == '\r') {
            line.pop_back();
        }

        const std::string trimmed = trim(line);

        if (trimmed.empty()) {
            continue;
        }

        if (trimmed[0] == '#') {
            output_lines.push_back(trimmed);
            continue;
        }

        const auto first = trimmed.find('|');
        const auto second =
            first == std::string::npos
                ? std::string::npos
                : trimmed.find('|', first + 1);

        if (first == std::string::npos || second == std::string::npos) {
            throw std::runtime_error(
                "Cannot compact invalid fact: " + trimmed
            );
        }

        const std::string instruction = trim(trimmed.substr(0, first));
        const std::string numbers =
            trim(trimmed.substr(first + 1, second - first - 1));
        const std::string expected = trim(trimmed.substr(second + 1));

        if (
            instruction.empty() ||
            numbers.empty() ||
            expected.empty()
        ) {
            throw std::runtime_error(
                "Cannot compact invalid fact: " + trimmed
            );
        }

        const ParsedInput parsed = parse_input_numbers(numbers, 0);
        const VaultAnswer answer = vault_ask(
            index_path,
            instruction,
            parsed,
            0,
            false,
            false
        );

        if (!answer.known) {
            throw std::runtime_error(
                "Cannot compact unknown instruction: " + instruction
            );
        }

        if (answer.result != expected) {
            throw std::runtime_error(
                "Cannot compact conflicting fact: " + trimmed
            );
        }

        ++before;
        const std::string key =
            instruction + "|" + numbers + "|" + expected;

        if (seen.contains(key)) {
            ++removed;
            continue;
        }

        seen.insert(key);
        output_lines.push_back(trimmed);
        ++after;
    }

    const bool should_write =
        !check_only &&
        (removed > 0 || !out_path.empty());

    if (should_write) {
        std::string content;

        for (const auto& output_line : output_lines) {
            content += output_line + "\n";
        }

        const std::filesystem::path temp_file =
            canonical_facts.string() + ".tmp";

        {
            std::ofstream output(
                temp_file,
                std::ios::binary | std::ios::trunc
            );

            if (!output) {
                throw std::runtime_error(
                    "Cannot write facts file: " + facts_path
                );
            }

            output << content;

            if (!output) {
                std::error_code remove_error;
                std::filesystem::remove(temp_file, remove_error);
                throw std::runtime_error(
                    "Cannot write facts file: " + facts_path
                );
            }
        }

        std::error_code rename_error;
        std::filesystem::rename(temp_file, canonical_output, rename_error);

        if (rename_error) {
            std::error_code remove_error;
            std::filesystem::remove(temp_file, remove_error);
            throw std::runtime_error(
                "Cannot replace facts file: " +
                (out_path.empty() ? facts_path : out_path)
            );
        }
    }

    return VaultCompactResult{
        output_relative.generic_string(),
        relative.generic_string(),
        before,
        after,
        removed
    };
}

std::string vault_facts_json(
    const std::string& file,
    const std::vector<VaultFactInspection>& facts
) {
    std::size_t valid = 0;

    for (const auto& fact : facts) {
        if (fact.status == "OK") {
            ++valid;
        }
    }

    std::ostringstream json;
    json
        << "{\"file\":\"" << json_escape(file)
        << "\",\"total\":" << facts.size()
        << ",\"valid\":" << valid
        << ",\"invalid\":" << (facts.size() - valid)
        << ",\"facts\":[";

    bool first = true;

    for (const auto& fact : facts) {
        if (!first) {
            json << ',';
        }

        first = false;

        json
            << "{\"instruction\":\"" << json_escape(fact.instruction)
            << "\",\"numbers\":\"" << json_escape(fact.numbers)
            << "\",\"expected\":\"" << json_escape(fact.expected)
            << "\",\"result\":\"" << json_escape(fact.result)
            << "\",\"expert\":\"" << json_escape(fact.expert)
            << "\",\"status\":\"" << json_escape(fact.status)
            << "\"}";
    }

    json << "]}";
    return json.str();
}

std::string vault_facts_file_name(
    const std::string& index_path,
    const std::string& facts_path
) {
    const std::filesystem::path index_file(index_path);
    const std::filesystem::path base_dir =
        index_file.parent_path().empty()
            ? std::filesystem::path(".")
            : index_file.parent_path();
    std::filesystem::path requested(facts_path);

    if (requested.is_relative()) {
        requested = base_dir / requested;
    }

    return std::filesystem::weakly_canonical(requested)
        .lexically_relative(std::filesystem::weakly_canonical(base_dir))
        .generic_string();
}

std::string handle_vault_facts(
    const std::string& vault_path,
    const std::string& query_string
) {
    if (vault_path.empty()) {
        return http_error(404, "Not Found", "Vault not configured");
    }

    std::string file;
    std::size_t pos = 0;

    while (pos < query_string.size()) {
        const auto amp = query_string.find('&', pos);
        const std::string part = query_string.substr(
            pos,
            amp == std::string::npos ? std::string::npos : amp - pos
        );
        const auto eq = part.find('=');

        if (eq != std::string::npos && part.substr(0, eq) == "file") {
            file = part.substr(eq + 1);
            break;
        }

        if (amp == std::string::npos) {
            break;
        }

        pos = amp + 1;
    }

    if (file.empty()) {
        return http_error(
            400,
            "Bad Request",
            "Invalid request: missing file"
        );
    }

    try {
        const auto facts = inspect_vault_facts(vault_path, file);
        return http_response(
            200,
            "OK",
            vault_facts_json(vault_facts_file_name(vault_path, file), facts)
        );
    } catch (const std::exception& error) {
        const std::string message = error.what();

        if (message.rfind("Facts file must be", 0) == 0) {
            return http_error(400, "Bad Request", message);
        }

        if (message.rfind("Cannot read facts file", 0) == 0) {
            return http_error(404, "Not Found", message);
        }

        return http_error(500, "Internal Server Error", message);
    }
}

bool expect_matches(
    const std::string& result,
    const std::string& expected_normalized
);

std::string vault_answer_json(
    const VaultAnswer& answer,
    bool has_expect = false,
    const std::string& expect_raw = std::string(),
    const std::string& expect_norm = std::string()
) {
    if (!answer.known) {
        std::string unknown_payload =
            "{\"answer\":\"UNKNOWN\",\"sentence\":\"UNKNOWN\",\"expert\":\"\",\"result\":\"\",\"margin\":0,\"known\":false,\"source\":\"\"";

        if (has_expect) {
            unknown_payload +=
                ",\"expect\":\"" + json_escape(expect_raw) +
                "\",\"match\":false";
        }

        unknown_payload += "}";
        return unknown_payload;
    }

    std::ostringstream out;
    out
        << "{\"answer\":\"" << json_escape(answer.answer)
        << "\",\"sentence\":\"" << json_escape(answer.sentence)
        << "\",\"expert\":\"" << json_escape(answer.expert)
        << "\",\"result\":\"" << json_escape(answer.result)
        << "\",\"margin\":" << answer.margin
        << ",\"known\":true,\"source\":\""
        << json_escape(answer.source) << "\"";

    if (has_expect) {
        const bool match = expect_matches(answer.result, expect_norm);
        out
            << ",\"expect\":\"" << json_escape(expect_raw)
            << "\",\"match\":" << (match ? "true" : "false");
    }

    out << "}";

    return out.str();
}

void infer_input_sentence(
    const Router& router,
    const std::string& instruction,
    const ParsedInput& input,
    int decimals = 0,
    bool fuzzy = false,
    bool synonyms = false
) {
    const auto decision =
        router.predict_opt_in(instruction, fuzzy, synonyms);

    if (!decision.known) {
        std::cout << "UNKNOWN\n";
        return;
    }

    const Expert expert =
        static_cast<Expert>(decision.expert);
    const std::string result =
        format_input_result(expert, input, decimals);

    std::cout
        << "EXPERT=" << EXPERT_NAMES[decision.expert]
        << " RESULT=" << result
        << " ROUTER_MARGIN=" << decision.margin
        << " SENTENCE="
        << format_sentence(
            expert,
            input.values,
            result,
            input.has_decimal ? decimals : 0
        )
        << '\n';
}

bool normalize_decimal_text(const std::string& raw, std::string& out) {
    std::size_t begin = 0;
    std::size_t end = raw.size();
    while (begin < end && std::isspace(static_cast<unsigned char>(raw[begin]))) ++begin;
    while (end > begin && std::isspace(static_cast<unsigned char>(raw[end - 1]))) --end;
    if (begin == end) return false;
    bool negative = false;
    if (raw[begin] == '+' || raw[begin] == '-') {
        negative = raw[begin] == '-';
        ++begin;
    }
    std::string integer_part;
    std::string fraction_part;
    bool seen_dot = false;
    for (std::size_t i = begin; i < end; ++i) {
        const char c = raw[i];
        if (c == '.') {
            if (seen_dot) return false;
            seen_dot = true;
            continue;
        }
        if (c < '0' || c > '9') return false;
        (seen_dot ? fraction_part : integer_part).push_back(c);
    }
    if (integer_part.empty() && fraction_part.empty()) return false;
    const std::size_t nonzero = integer_part.find_first_not_of('0');
    integer_part = (nonzero == std::string::npos) ? "0" : integer_part.substr(nonzero);
    while (!fraction_part.empty() && fraction_part.back() == '0') fraction_part.pop_back();
    if (integer_part == "0" && fraction_part.empty()) negative = false;
    out = (negative ? "-" : "") + integer_part + (fraction_part.empty() ? "" : "." + fraction_part);
    return true;
}

bool expect_matches(const std::string& result, const std::string& expected_normalized) {
    std::string normalized;
    if (!normalize_decimal_text(result, normalized)) return false;
    return normalized == expected_normalized;
}

std::string csv_field(const std::string& value) {
    bool needs_quote = false;

    for (const char c : value) {
        if (c == ',' || c == '"' || c == '\r' || c == '\n') {
            needs_quote = true;
            break;
        }
    }

    if (!needs_quote) {
        return value;
    }

    std::string out = "\"";

    for (const char c : value) {
        if (c == '"') {
            out += "\"\"";
        } else {
            out += c;
        }
    }

    out += "\"";
    return out;
}

void split_pipe_parts(
    const std::string& line,
    std::string& instruction,
    std::string& numbers
) {
    const std::size_t bar = line.find('|');

    if (bar == std::string::npos) {
        instruction = trim(line);
        numbers.clear();
        return;
    }

    instruction = trim(line.substr(0, bar));
    numbers = trim(line.substr(bar + 1));
}

std::string load_numbers_file(const std::string& path) {
    std::ifstream input(path);

    if (!input) {
        throw std::runtime_error(
            "Cannot open numbers file: " + path
        );
    }

    std::string joined;
    bool any = false;
    std::string line;

    while (std::getline(input, line)) {
        const std::size_t first =
            line.find_first_not_of(" \t\r\n");

        if (first == std::string::npos) {
            continue;
        }

        if (line[first] == '#') {
            continue;
        }

        std::string token;

        const auto flush = [&]() {
            if (token.empty()) {
                return;
            }

            if (any) {
                joined.push_back(' ');
            }

            joined += token;
            token.clear();
            any = true;
        };

        for (const char c : line) {
            if (c == ' ' || c == '\t' || c == '\r' || c == ',' || c == ';') {
                flush();
            } else {
                token.push_back(c);
            }
        }

        flush();
    }

    if (!any) {
        throw std::runtime_error(
            "Empty numbers file: " + path
        );
    }

    return joined;
}

std::string answer_json(
    const Router& router,
    const std::string& instruction,
    const ParsedInput& input,
    int decimals = 0,
    bool fuzzy = false,
    bool synonyms = false,
    RoundMode mode = RoundMode::HalfUp,
    bool has_expect = false,
    const std::string& expect_raw = std::string(),
    const std::string& expect_norm = std::string()
) {
    const auto decision =
        router.predict_opt_in(instruction, fuzzy, synonyms);

    if (!decision.known) {
        std::string unknown_payload =
            "{\"answer\":\"UNKNOWN\",\"sentence\":\"UNKNOWN\",\"expert\":\"\",\"result\":\"\",\"margin\":0,\"known\":false";

        if (has_expect) {
            unknown_payload +=
                ",\"expect\":\"" + json_escape(expect_raw) +
                "\",\"match\":false";
        }

        unknown_payload += "}";
        return unknown_payload;
    }

    const Expert expert =
        static_cast<Expert>(decision.expert);
    const std::string result =
        format_input_result(expert, input, decimals, mode);
    const std::string answer =
        format_answer(
            router,
            instruction,
            input,
            decimals,
            fuzzy,
            synonyms,
            mode
        );
    const std::string sentence =
        format_sentence_field(
            router,
            instruction,
            input,
            decimals,
            fuzzy,
            synonyms,
            mode
        );

    std::ostringstream out;
    out
        << "{\"answer\":\"" << json_escape(answer)
        << "\",\"sentence\":\"" << json_escape(sentence)
        << "\",\"expert\":\"" << EXPERT_NAMES[decision.expert]
        << "\",\"result\":\"" << json_escape(result)
        << "\",\"margin\":" << decision.margin
        << ",\"known\":true";

    if (has_expect) {
        const bool match = expect_matches(result, expect_norm);
        out
            << ",\"expect\":\"" << json_escape(expect_raw)
            << "\",\"match\":" << (match ? "true" : "false");
    }

    out << "}";

    return out.str();
}

std::string handle_ask(
    const Router& router,
    const std::string& body,
    int default_decimals = 0,
    bool default_fuzzy = false,
    bool default_synonyms = false
) {
    std::string prompt;
    std::size_t end_pos = 0;

    if (!json_string_field(body, 0, "prompt", prompt, end_pos)) {
        return http_error(
            400,
            "Bad Request",
            "Invalid request: missing prompt"
        );
    }

    bool fuzzy = default_fuzzy;
    bool parsed_fuzzy = false;

    if (json_bool_field(body, "fuzzy", parsed_fuzzy)) {
        fuzzy = parsed_fuzzy;
    }

    bool synonyms = default_synonyms;
    bool parsed_synonyms = false;

    if (json_bool_field(body, "synonyms", parsed_synonyms)) {
        synonyms = parsed_synonyms;
    }

    int decimals = default_decimals;
    Integer parsed_decimals = 0;

    if (json_integer_field(body, "decimals", parsed_decimals)) {
        if (parsed_decimals < 0 || parsed_decimals > MAX_DECIMALS) {
            return http_error(
                400,
                "Bad Request",
                "Invalid decimals (0..6)"
            );
        }

        decimals = static_cast<int>(parsed_decimals);
    }

    RoundMode round_mode = RoundMode::HalfUp;
    {
        std::string round_raw;
        bool round_present = false;

        if (json_raw_field(body, "round", round_raw, round_present)) {
            try {
                round_mode = parse_round_mode(round_raw);
            } catch (const std::exception& error) {
                return http_error(400, "Bad Request", error.what());
            }
        } else if (round_present) {
            return http_error(
                400,
                "Bad Request",
                "Invalid round mode (expected half-up|half-even|trunc)"
            );
        }
    }

    bool has_expect = false;
    std::string expect_raw;
    std::string expect_norm;
    {
        std::string expect_value;
        bool expect_present = false;

        if (json_raw_field(body, "expect", expect_value, expect_present)) {
            if (!normalize_decimal_text(expect_value, expect_norm)) {
                return http_error(
                    400,
                    "Bad Request",
                    "Invalid expect value: " + expect_value
                );
            }

            expect_raw = expect_value;
            has_expect = true;
        } else if (expect_present) {
            return http_error(
                400,
                "Bad Request",
                "Invalid expect value"
            );
        }
    }

    std::string instruction;
    ParsedInput input;

    try {
        if (!split_chat_prompt(prompt, instruction, input, decimals)) {
            return http_error(
                400,
                "Bad Request",
                "Invalid prompt: expected '<instruction> | <numbers>'"
            );
        }
    } catch (const std::exception& error) {
        return http_error(400, "Bad Request", error.what());
    }

    return http_response(
        200,
        "OK",
        answer_json(
            router,
            instruction,
            input,
            decimals,
            fuzzy,
            synonyms,
            round_mode,
            has_expect,
            expect_raw,
            expect_norm
        )
    );
}

std::string g_serve_record_facts;

std::string handle_vault_ask(
    const std::string& vault_path,
    const std::string& body,
    int default_decimals = 0,
    bool default_fuzzy = false,
    bool default_synonyms = false
) {
    if (vault_path.empty()) {
        return http_error(
            404,
            "Not Found",
            "Vault not configured"
        );
    }

    std::string prompt;
    std::size_t end_pos = 0;

    if (!json_string_field(body, 0, "prompt", prompt, end_pos)) {
        return http_error(
            400,
            "Bad Request",
            "Invalid request: missing prompt"
        );
    }

    bool fuzzy = default_fuzzy;
    bool parsed_fuzzy = false;

    if (json_bool_field(body, "fuzzy", parsed_fuzzy)) {
        fuzzy = parsed_fuzzy;
    }

    bool synonyms = default_synonyms;
    bool parsed_synonyms = false;

    if (json_bool_field(body, "synonyms", parsed_synonyms)) {
        synonyms = parsed_synonyms;
    }

    int decimals = default_decimals;
    Integer parsed_decimals = 0;

    if (json_integer_field(body, "decimals", parsed_decimals)) {
        if (parsed_decimals < 0 || parsed_decimals > MAX_DECIMALS) {
            return http_error(
                400,
                "Bad Request",
                "Invalid decimals (0..6)"
            );
        }

        decimals = static_cast<int>(parsed_decimals);
    }

    RoundMode round_mode = RoundMode::HalfUp;
    {
        std::string round_raw;
        bool round_present = false;

        if (json_raw_field(body, "round", round_raw, round_present)) {
            try {
                round_mode = parse_round_mode(round_raw);
            } catch (const std::exception& error) {
                return http_error(400, "Bad Request", error.what());
            }
        } else if (round_present) {
            return http_error(
                400,
                "Bad Request",
                "Invalid round mode (expected half-up|half-even|trunc)"
            );
        }
    }

    bool has_expect = false;
    std::string expect_raw;
    std::string expect_norm;
    {
        std::string expect_value;
        bool expect_present = false;

        if (json_raw_field(body, "expect", expect_value, expect_present)) {
            if (!normalize_decimal_text(expect_value, expect_norm)) {
                return http_error(
                    400,
                    "Bad Request",
                    "Invalid expect value: " + expect_value
                );
            }

            expect_raw = expect_value;
            has_expect = true;
        } else if (expect_present) {
            return http_error(
                400,
                "Bad Request",
                "Invalid expect value"
            );
        }
    }

    std::string record_facts_path = g_serve_record_facts;
    {
        std::string request_record_facts;
        std::size_t record_end = 0;

        if (
            json_string_field(
                body,
                0,
                "record_facts",
                request_record_facts,
                record_end
            ) &&
            !trim(request_record_facts).empty()
        ) {
            record_facts_path = trim(request_record_facts);
        }
    }

    std::string instruction;
    ParsedInput input;

    try {
        if (!split_chat_prompt(prompt, instruction, input, decimals)) {
            return http_error(
                400,
                "Bad Request",
                "Invalid prompt: expected '<instruction> | <numbers>'"
            );
        }
    } catch (const std::exception& error) {
        return http_error(400, "Bad Request", error.what());
    }

    try {
        const VaultAnswer answer = vault_ask(
            vault_path,
            instruction,
            input,
            decimals,
            fuzzy,
            synonyms,
            round_mode
        );

        if (!record_facts_path.empty() && answer.known) {
            std::string record_instruction;
            std::string record_numbers;
            const auto bar = prompt.find('|');

            if (bar != std::string::npos) {
                record_instruction = trim(prompt.substr(0, bar));
                record_numbers = trim(prompt.substr(bar + 1));
            } else {
                std::istringstream stream(prompt);
                std::vector<std::string> tokens;
                std::string token;

                while (stream >> token) {
                    tokens.push_back(token);
                }

                std::size_t first_number = tokens.size();

                while (
                    first_number > 0 &&
                    is_number_token(tokens[first_number - 1])
                ) {
                    --first_number;
                }

                if (
                    first_number > 0 &&
                    first_number < tokens.size()
                ) {
                    for (std::size_t i = 0; i < first_number; ++i) {
                        if (i != 0) {
                            record_instruction += ' ';
                        }

                        record_instruction += tokens[i];
                    }

                    for (
                        std::size_t i = first_number;
                        i < tokens.size();
                        ++i
                    ) {
                        if (i != first_number) {
                            record_numbers += ' ';
                        }

                        record_numbers += tokens[i];
                    }
                }
            }

            if (
                !record_instruction.empty() &&
                !record_numbers.empty()
            ) {
                std::string facts_path = record_facts_path;
                const std::filesystem::path facts_relative(facts_path);

                if (facts_relative.is_relative()) {
                    const std::filesystem::path base_dir =
                        std::filesystem::path(vault_path).parent_path();

                    if (!base_dir.empty()) {
                        facts_path =
                            (base_dir / facts_relative)
                                .lexically_normal()
                                .string();
                    }
                }

                try {
                    record_vault_facts(
                        vault_path,
                        facts_path,
                        {{record_instruction, record_numbers}}
                    );
                } catch (const std::exception&) {
                }
            }
        }

        return http_response(
            200,
            "OK",
            vault_answer_json(
                answer,
                has_expect,
                expect_raw,
                expect_norm
            )
        );
    } catch (const std::exception& error) {
        return http_error(
            500,
            "Internal Server Error",
            error.what()
        );
    }
}

std::string handle_vault_compact(
    const std::string& vault_path,
    const std::string& body
) {
    if (vault_path.empty()) {
        return http_error(
            404,
            "Not Found",
            "Vault not configured"
        );
    }

    std::string file;
    std::size_t end_pos = 0;

    if (
        !json_string_field(body, 0, "file", file, end_pos) ||
        trim(file).empty()
    ) {
        return http_error(
            400,
            "Bad Request",
            "Invalid request: missing file"
        );
    }

    bool check_only = false;
    bool parsed_check = false;

    if (json_bool_field(body, "check", parsed_check)) {
        check_only = parsed_check;
    }

    std::string out_path;
    std::size_t out_end = 0;

    if (json_string_field(body, 0, "out", out_path, out_end)) {
        out_path = trim(out_path);
    }

    if (check_only && !out_path.empty()) {
        return http_error(
            400,
            "Bad Request",
            "Cannot combine --check and --out"
        );
    }

    try {
        const VaultCompactResult result =
            compact_vault_facts(
                vault_path,
                trim(file),
                check_only,
                out_path
            );

        const bool has_out = !out_path.empty();

        std::ostringstream json;
        json
            << "{\"file\":\"" << json_escape(result.file)
            << "\",\"before\":" << result.before
            << ",\"after\":" << result.after
            << ",\"removed\":" << result.removed;

        if (has_out) {
            json
                << ",\"source\":\""
                << json_escape(result.source) << "\"";
        }

        if (check_only) {
            json << ",\"check\":true";
        }

        json << '}';

        return http_response(200, "OK", json.str());
    } catch (const std::exception& error) {
        const std::string message = error.what();

        if (
            message.rfind("Facts file must be", 0) == 0 ||
            message.rfind("Output file must be", 0) == 0 ||
            message.rfind("Cannot combine", 0) == 0 ||
            message.rfind("Cannot compact", 0) == 0
        ) {
            return http_error(400, "Bad Request", message);
        }

        if (message.rfind("Cannot read facts file", 0) == 0) {
            return http_error(404, "Not Found", message);
        }

        return http_error(500, "Internal Server Error", message);
    }
}

std::string handle_vault_record(
    const std::string& vault_path,
    const std::string& body
) {
    if (vault_path.empty()) {
        return http_error(
            404,
            "Not Found",
            "Vault not configured"
        );
    }

    std::string facts_file;
    std::size_t end_pos = 0;

    if (
        !json_string_field(body, 0, "facts_file", facts_file, end_pos) ||
        trim(facts_file).empty()
    ) {
        return http_error(
            400,
            "Bad Request",
            "Invalid request: missing facts_file"
        );
    }

    const std::size_t facts_key = body.find("\"facts\"");
    std::size_t pos = std::string::npos;

    if (facts_key != std::string::npos) {
        pos = json_skip_ws(body, facts_key + 7);

        if (pos < body.size() && body[pos] == ':') {
            pos = json_skip_ws(body, pos + 1);

            if (pos >= body.size() || body[pos] != '[') {
                pos = std::string::npos;
            }
        } else {
            pos = std::string::npos;
        }
    }

    if (pos == std::string::npos) {
        return http_error(
            400,
            "Bad Request",
            "Invalid request: missing facts"
        );
    }

    ++pos;

    std::vector<std::pair<std::string, std::string>> queries;

    while (true) {
        pos = json_skip_ws(body, pos);

        if (pos >= body.size()) {
            return http_error(
                400,
                "Bad Request",
                "Invalid request: invalid facts"
            );
        }

        if (body[pos] == ']') {
            break;
        }

        if (body[pos] == ',') {
            ++pos;
            continue;
        }

        if (body[pos] != '{') {
            return http_error(
                400,
                "Bad Request",
                "Invalid request: invalid facts entry"
            );
        }

        const std::size_t close = body.find('}', pos + 1);

        if (close == std::string::npos) {
            return http_error(
                400,
                "Bad Request",
                "Invalid request: invalid facts entry"
            );
        }

        const std::string item = body.substr(pos, close - pos + 1);
        std::string instruction;
        std::string numbers;
        std::size_t item_end = 0;

        if (
            !json_string_field(item, 0, "instruction", instruction, item_end) ||
            !json_string_field(item, 0, "numbers", numbers, item_end) ||
            trim(instruction).empty() ||
            trim(numbers).empty()
        ) {
            return http_error(
                400,
                "Bad Request",
                "Invalid request: invalid fact at index " +
                std::to_string(queries.size())
            );
        }

        queries.emplace_back(trim(instruction), trim(numbers));
        pos = close + 1;
    }

    if (queries.empty()) {
        return http_error(
            400,
            "Bad Request",
            "Invalid request: missing facts"
        );
    }

    std::string resolved_facts = facts_file;
    {
        const std::filesystem::path facts_relative(facts_file);

        if (facts_relative.is_relative()) {
            const std::filesystem::path base_dir =
                std::filesystem::path(vault_path).parent_path();

            if (!base_dir.empty()) {
                resolved_facts =
                    (base_dir / facts_relative).lexically_normal().string();
            }
        }
    }

    try {
        const auto records = record_vault_facts(
            vault_path,
            resolved_facts,
            queries
        );

        std::ostringstream json;
        json
            << "{\"file\":\"" << json_escape(records.front().file)
            << "\",\"count\":" << records.size()
            << ",\"facts\":[";

        bool first = true;

        for (const auto& record : records) {
            if (!first) {
                json << ',';
            }

            first = false;

            json
                << "{\"instruction\":\"" << json_escape(record.instruction)
                << "\",\"numbers\":\"" << json_escape(record.numbers)
                << "\",\"expert\":\"" << json_escape(record.expert)
                << "\",\"result\":\"" << json_escape(record.result)
                << "\",\"source\":\"" << json_escape(record.source)
                << "\",\"file\":\"" << json_escape(record.file)
                << "\",\"appended\":"
                << (record.appended ? "true" : "false")
                << '}';
        }

        json << "]}";

        return http_response(200, "OK", json.str());
    } catch (const std::exception& error) {
        const std::string message = error.what();

        if (
            message.rfind("Cannot record unknown", 0) == 0 ||
            message.rfind("Conflicting fact", 0) == 0 ||
            message.rfind("Facts file must be", 0) == 0 ||
            message.rfind("Invalid integer", 0) == 0 ||
            message.rfind("Invalid number", 0) == 0 ||
            message.rfind("Decimal input requires", 0) == 0 ||
            message.rfind("Too many decimal digits", 0) == 0 ||
            message.rfind("Input value outside supported range", 0) == 0 ||
            message.rfind("Empty input sequence", 0) == 0 ||
            message.rfind("Numeric sequence too large", 0) == 0 ||
            message.rfind("Invalid decimals", 0) == 0
        ) {
            return http_error(400, "Bad Request", message);
        }

        return http_error(500, "Internal Server Error", message);
    }
}

std::string handle_explain(
    const Router& router,
    const std::string& body,
    bool default_fuzzy = false,
    bool default_synonyms = false
) {
    std::string prompt;
    std::size_t end_pos = 0;

    if (!json_string_field(body, 0, "prompt", prompt, end_pos)) {
        return http_error(
            400,
            "Bad Request",
            "Invalid request: missing prompt"
        );
    }

    bool fuzzy = default_fuzzy;
    bool parsed_fuzzy = false;

    if (json_bool_field(body, "fuzzy", parsed_fuzzy)) {
        fuzzy = parsed_fuzzy;
    }

    bool synonyms = default_synonyms;
    bool parsed_synonyms = false;

    if (json_bool_field(body, "synonyms", parsed_synonyms)) {
        synonyms = parsed_synonyms;
    }

    std::string instruction;
    ParsedInput input;

    try {
        if (!split_chat_prompt(prompt, instruction, input, 0)) {
            return http_error(
                400,
                "Bad Request",
                "Invalid prompt: expected '<instruction> | <numbers>'"
            );
        }
    } catch (const std::exception& error) {
        return http_error(400, "Bad Request", error.what());
    }

    const auto explanation =
        router.explain(instruction, fuzzy, synonyms);

    return http_response(200, "OK", explanation_json(explanation));
}

std::string handle_completion(
    const Router& router,
    const std::string& body,
    int default_decimals = 0,
    bool default_fuzzy = false,
    bool default_synonyms = false
) {
    std::string prompt;
    std::size_t end_pos = 0;

    if (!json_string_field(body, 0, "prompt", prompt, end_pos)) {
        return http_error(
            400,
            "Bad Request",
            "Invalid request: missing prompt"
        );
    }

    int decimals = default_decimals;
    Integer parsed_decimals = 0;

    if (json_integer_field(body, "decimals", parsed_decimals)) {
        if (
            parsed_decimals < 0 ||
            parsed_decimals > MAX_DECIMALS
        ) {
            return http_error(
                400,
                "Bad Request",
                "Invalid decimals (0..6)"
            );
        }

        decimals = static_cast<int>(parsed_decimals);
    }

    bool fuzzy = default_fuzzy;
    bool parsed_fuzzy = false;

    if (json_bool_field(body, "fuzzy", parsed_fuzzy)) {
        fuzzy = parsed_fuzzy;
    }

    bool synonyms = default_synonyms;
    bool parsed_synonyms = false;

    if (json_bool_field(body, "synonyms", parsed_synonyms)) {
        synonyms = parsed_synonyms;
    }

    std::string instruction;
    ParsedInput input;

    try {
        if (!split_chat_prompt(prompt, instruction, input, decimals)) {
            return http_error(
                400,
                "Bad Request",
                "Invalid prompt: expected '<instruction> | <numbers>'"
            );
        }
    } catch (const std::exception& error) {
        return http_error(400, "Bad Request", error.what());
    }

    const std::string answer = format_answer(
        router,
        instruction,
        input,
        decimals,
        fuzzy,
        synonyms
    );

    const std::string sentence = format_sentence_field(
        router,
        instruction,
        input,
        decimals,
        fuzzy,
        synonyms
    );

    std::ostringstream json;

    json
        << "{\"id\":\"cmpl-rb1\","
        << "\"object\":\"text_completion\","
        << "\"created\":0,"
        << "\"model\":\"rb1\","
        << "\"choices\":[{\"text\":\""
        << json_escape(answer)
        << "\",\"index\":0,\"logprobs\":null,"
        << "\"finish_reason\":\"stop\"}],"
        << "\"sentence\":\""
        << json_escape(sentence)
        << "\","
        << "\"usage\":{\"prompt_tokens\":0,"
        << "\"completion_tokens\":0,"
        << "\"total_tokens\":0}}";

    return http_response(200, "OK", json.str());
}

std::string handle_chat_completion(
    const Router& router,
    const std::string& body,
    int default_decimals = 0,
    bool default_fuzzy = false,
    bool default_synonyms = false
) {
    std::string content;

    if (!extract_last_user_content(body, content)) {
        return http_error(
            400,
            "Bad Request",
            "Invalid request: missing user message"
        );
    }

    int decimals = default_decimals;
    Integer parsed_decimals = 0;

    if (json_integer_field(body, "decimals", parsed_decimals)) {
        if (
            parsed_decimals < 0 ||
            parsed_decimals > MAX_DECIMALS
        ) {
            return http_error(
                400,
                "Bad Request",
                "Invalid decimals (0..6)"
            );
        }

        decimals = static_cast<int>(parsed_decimals);
    }

    bool fuzzy = default_fuzzy;
    bool parsed_fuzzy = false;

    if (json_bool_field(body, "fuzzy", parsed_fuzzy)) {
        fuzzy = parsed_fuzzy;
    }

    bool synonyms = default_synonyms;
    bool parsed_synonyms = false;

    if (json_bool_field(body, "synonyms", parsed_synonyms)) {
        synonyms = parsed_synonyms;
    }

    std::string instruction;
    ParsedInput input;

    try {
        if (!split_chat_prompt(content, instruction, input, decimals)) {
            return http_error(
                400,
                "Bad Request",
                "Invalid prompt: expected '<instruction> | <numbers>'"
            );
        }
    } catch (const std::exception& error) {
        return http_error(400, "Bad Request", error.what());
    }

    const std::string answer = format_answer(
        router,
        instruction,
        input,
        decimals,
        fuzzy,
        synonyms
    );

    if (json_stream_requested(body)) {
        std::ostringstream sse;

        sse
            << "data: {\"id\":\"chatcmpl-rb1\","
            << "\"object\":\"chat.completion.chunk\","
            << "\"created\":0,\"model\":\"rb1\","
            << "\"choices\":[{\"index\":0,"
            << "\"delta\":{\"role\":\"assistant\","
            << "\"content\":\"" << json_escape(answer) << "\"},"
            << "\"finish_reason\":null}]}\n\n"
            << "data: {\"id\":\"chatcmpl-rb1\","
            << "\"object\":\"chat.completion.chunk\","
            << "\"created\":0,\"model\":\"rb1\","
            << "\"choices\":[{\"index\":0,\"delta\":{},"
            << "\"finish_reason\":\"stop\"}],"
            << "\"sentence\":\""
            << json_escape(
                format_sentence_field(
                    router,
                    instruction,
                    input,
                    decimals,
                    fuzzy,
                    synonyms
                )
            )
            << "\"}\n\n"
            << "data: [DONE]\n\n";

        return http_sse_response(sse.str());
    }

    std::ostringstream json;

    json
        << "{\"id\":\"chatcmpl-rb1\","
        << "\"object\":\"chat.completion\","
        << "\"created\":0,"
        << "\"model\":\"rb1\","
        << "\"choices\":[{\"index\":0,"
        << "\"message\":{\"role\":\"assistant\","
        << "\"content\":\"" << json_escape(answer) << "\"},"
        << "\"finish_reason\":\"stop\"}],"
        << "\"sentence\":\""
        << json_escape(
            format_sentence_field(
                router,
                instruction,
                input,
                decimals,
                fuzzy,
                synonyms
            )
        )
        << "\","
        << "\"usage\":{\"prompt_tokens\":0,"
        << "\"completion_tokens\":0,"
        << "\"total_tokens\":0}}";

    return http_response(200, "OK", json.str());
}

#if !defined(_WIN32)
std::string handle_http_request(
    const Router& router,
    int fd,
    const std::string& api_key,
    int default_decimals = 0,
    bool default_fuzzy = false,
    bool default_synonyms = false,
    bool reused_connection = false,
    const std::string& vault_path = std::string()
) {
    static unsigned long request_counter = 0;

    http_keep_alive_requested = false;
    http_request_id = "rb1-" + std::to_string(++request_counter);
    http_request_method.clear();
    http_request_path.clear();
    http_response_status = 0;

    std::string buffer;
    std::array<char, 4096> chunk{};
    std::size_t header_end = std::string::npos;

    while (header_end == std::string::npos) {
        const ssize_t count = ::recv(
            fd,
            chunk.data(),
            chunk.size(),
            0
        );

        if (count <= 0) {
            if (reused_connection && count == 0) {
                return std::string();
            }

            return http_error(400, "Bad Request", "Empty request");
        }

        buffer.append(chunk.data(), static_cast<std::size_t>(count));

        if (buffer.size() > 1024 * 1024) {
            return http_error(413, "Payload Too Large", "Request too large");
        }

        header_end = buffer.find("\r\n\r\n");
    }

    const std::size_t line_end = buffer.find("\r\n");

    if (line_end == std::string::npos) {
        return http_error(400, "Bad Request", "Malformed request line");
    }

    std::istringstream request_line(buffer.substr(0, line_end));
    std::string method;
    std::string target;
    std::string version;

    if (!(request_line >> method >> target)) {
        return http_error(400, "Bad Request", "Malformed request line");
    }

    request_line >> version;

    std::size_t content_length = 0;
    std::string authorization;
    std::string connection_header;
    std::string request_id_header;

    {
        std::istringstream headers(
            buffer.substr(
                line_end + 2,
                header_end - line_end - 2
            )
        );
        std::string line;

        while (std::getline(headers, line)) {
            if (!line.empty() && line.back() == '\r') {
                line.pop_back();
            }

            const auto colon = line.find(':');

            if (colon == std::string::npos) {
                continue;
            }

            std::string name = line.substr(0, colon);

            std::transform(
                name.begin(),
                name.end(),
                name.begin(),
                [](unsigned char c) {
                    return static_cast<char>(std::tolower(c));
                }
            );

            if (name == "content-length") {
                const Integer parsed = parse_integer(
                    trim(line.substr(colon + 1))
                );

                if (parsed < 0) {
                    return http_error(400, "Bad Request", "Invalid Content-Length");
                }

                if (parsed > static_cast<Integer>(MAX_HTTP_BODY)) {
                    return http_error(
                        413,
                        "Payload Too Large",
                        "Request body exceeds 1 MiB"
                    );
                }

                content_length = static_cast<std::size_t>(parsed);
            } else if (name == "authorization") {
                authorization = trim(line.substr(colon + 1));
            } else if (name == "x-request-id") {
                request_id_header = trim(line.substr(colon + 1));
            } else if (name == "connection") {
                connection_header = trim(line.substr(colon + 1));

                std::transform(
                    connection_header.begin(),
                    connection_header.end(),
                    connection_header.begin(),
                    [](unsigned char c) {
                        return static_cast<char>(std::tolower(c));
                    }
                );
            }
        }
    }

    const std::size_t body_start = header_end + 4;

    while (buffer.size() < body_start + content_length) {
        const ssize_t count = ::recv(
            fd,
            chunk.data(),
            chunk.size(),
            0
        );

        if (count <= 0) {
            return http_error(400, "Bad Request", "Truncated body");
        }

        buffer.append(chunk.data(), static_cast<std::size_t>(count));

        if (buffer.size() > body_start + MAX_HTTP_BODY) {
            return http_error(
                413,
                "Payload Too Large",
                "Request body exceeds 1 MiB"
            );
        }
    }

    http_keep_alive_requested =
        connection_header.empty()
            ? version == "HTTP/1.1"
            : connection_header.find("keep-alive") != std::string::npos;

    if (http_request_id_valid(request_id_header)) {
        http_request_id = request_id_header;
    }

    const std::string body = buffer.substr(body_start, content_length);
    const auto query = target.find('?');
    const std::string path = query == std::string::npos
        ? target
        : target.substr(0, query);

    http_request_method = method;
    http_request_path = path;

    if (
        !api_key.empty() &&
        path.starts_with("/v1/") &&
        authorization != "Bearer " + api_key
    ) {
        return http_error(
            401,
            "Unauthorized",
            "Invalid or missing API key"
        );
    }

    if (method == "GET" && path == "/health") {
        return http_response(
            200,
            "OK",
            "{\"status\":\"ok\"}"
        );
    }

    if (method == "GET" && path == "/v1/models") {
        return http_response(
            200,
            "OK",
            "{\"object\":\"list\",\"data\":[{\"id\":\"rb1\","
            "\"object\":\"model\",\"created\":0,"
            "\"owned_by\":\"red-bean\"}]}"
        );
    }

    if (method == "GET" && path == "/v1/version") {
        std::ostringstream json;
        json
            << "{\"version\":\"" << RB1_VERSION
            << "\",\"profiles\":[\"RB1_ROUTER_LAB_V1\",\"RB1W1\","
            << "\"RB1W2\",\"RBN3CORE\"],\"experts\":"
            << EXPERT_COUNT
            << ",\"runtime\":\"C++20 CPU\"}";

        return http_response(200, "OK", json.str());
    }

    if (method == "POST" && path == "/v1/stats/reset") {
        http_server_stats = HttpServerStats{};
        return http_response(200, "OK", "{\"reset\":true}");
    }

    if (method == "GET" && path == "/v1/stats") {
        const auto uptime_seconds =
            std::chrono::duration_cast<std::chrono::seconds>(
                std::chrono::steady_clock::now() -
                http_server_stats.started_at
            ).count();
        std::ostringstream json;
        json
            << "{\"uptime_seconds\":" << uptime_seconds
            << ",\"requests_total\":"
            << http_server_stats.requests_total
            << ",\"requests_by_status\":{";

        bool first_status = true;

        for (const auto& [status, count] :
            http_server_stats.requests_by_status) {
            if (!first_status) {
                json << ',';
            }

            first_status = false;
            json << '\"' << status << "\":" << count;
        }

        json
            << "},\"bytes_sent_total\":"
            << http_server_stats.bytes_sent_total
            << ",\"keep_alive_connections\":"
            << http_server_stats.keep_alive_connections << '}';

        return http_response(200, "OK", json.str());
    }

    if (method == "GET" && path == "/v1/lut") {
        return http_response(
            200,
            "OK",
            lut_summary_json(synthesize_lut(router))
        );
    }

    if (method == "GET" && path == "/v1/vault") {
        if (vault_path.empty()) {
            return http_error(
                404,
                "Not Found",
                "Vault not configured"
            );
        }

        try {
            const VaultSummary summary = load_vault(vault_path);
            std::ostringstream json;
            json
                << "{\"base\":\"" << json_escape(summary.base)
                << "\",\"links\":[";

            bool first = true;

            for (const auto& link : summary.links) {
                if (!first) {
                    json << ',';
                }

                first = false;

                json
                    << "{\"path\":\"" << json_escape(link.path)
                    << "\",\"expert\":\"" << json_escape(link.expert)
                    << "\",\"bytes\":" << link.bytes
                    << '}';
            }

            json
                << "],\"total_bytes\":" << summary.total_bytes
                << '}';

            return http_response(200, "OK", json.str());
        } catch (const std::exception& error) {
            return http_error(
                500,
                "Internal Server Error",
                error.what()
            );
        }
    }

    if (method == "GET" && path == "/v1/vault/facts") {
        const std::string query_string =
            query == std::string::npos
                ? std::string()
                : target.substr(query + 1);

        return handle_vault_facts(vault_path, query_string);
    }

    if (method == "GET" && path == "/v1/experts") {
        std::ostringstream json;
        json << "{\"experts\":[";

        for (std::size_t i = 0; i < EXPERT_COUNT; ++i) {
            if (i != 0) {
                json << ',';
            }

            json << '\"' << EXPERT_NAMES[i] << '\"';
        }

        json << "],\"count\":" << EXPERT_COUNT << '}';

        return http_response(200, "OK", json.str());
    }

    if (method == "POST" && path == "/v1/chat/completions") {
        return handle_chat_completion(
            router,
            body,
            default_decimals,
            default_fuzzy,
            default_synonyms
        );
    }

    if (method == "POST" && path == "/v1/completions") {
        return handle_completion(
            router,
            body,
            default_decimals,
            default_fuzzy,
            default_synonyms
        );
    }

    if (method == "POST" && path == "/v1/vault/ask") {
        return handle_vault_ask(
            vault_path,
            body,
            default_decimals,
            default_fuzzy,
            default_synonyms
        );
    }

    if (method == "POST" && path == "/v1/vault/compact") {
        return handle_vault_compact(vault_path, body);
    }

    if (method == "POST" && path == "/v1/vault/record") {
        return handle_vault_record(vault_path, body);
    }

    if (method == "POST" && path == "/v1/ask") {
        return handle_ask(
            router,
            body,
            default_decimals,
            default_fuzzy,
            default_synonyms
        );
    }

    if (method == "POST" && path == "/v1/explain") {
        return handle_explain(
            router,
            body,
            default_fuzzy,
            default_synonyms
        );
    }

    return http_error(404, "Not Found", "Not found");
}

volatile std::sig_atomic_t shutdown_requested = 0;

void handle_shutdown_signal(int) {
    shutdown_requested = 1;
}

constexpr int SERVE_DEFAULT_IDLE_TIMEOUT_SECONDS = 30;
constexpr int SERVE_DEFAULT_MAX_REQUESTS = 100;

int serve_http(
    const Router& router,
    int port,
    const std::string& api_key,
    int default_decimals = 0,
    bool default_fuzzy = false,
    bool default_synonyms = false,
    int idle_timeout_seconds = SERVE_DEFAULT_IDLE_TIMEOUT_SECONDS,
    int max_requests_per_connection = SERVE_DEFAULT_MAX_REQUESTS,
    bool quiet = false,
    const std::string& log_path = std::string(),
    bool log_json = false,
    std::size_t log_max_bytes = 0,
    int log_keep = 3,
    const std::string& vault_path = std::string()
) {
    http_server_stats = HttpServerStats{};
    std::ofstream log_file;

    if (!log_path.empty()) {
        log_file.open(log_path, std::ios::app);

        if (!log_file) {
            throw std::runtime_error(
                "Cannot open log file: " + log_path
            );
        }
    }

    auto rotate_log = [&]() {
        if (log_max_bytes == 0 || !log_file.is_open()) {
            return;
        }

        log_file.flush();

        const long long size = static_cast<long long>(
            std::filesystem::file_size(
                std::filesystem::path(log_path)
            )
        );

        if (static_cast<std::size_t>(size) < log_max_bytes) {
            return;
        }

        log_file.close();

        std::error_code shift_error;

        for (int index = log_keep - 1; index >= 1; --index) {
            const std::string from =
                log_path + "." + std::to_string(index);
            const std::string to =
                log_path + "." + std::to_string(index + 1);

            if (std::filesystem::exists(std::filesystem::path(from))) {
                std::filesystem::rename(
                    std::filesystem::path(from),
                    std::filesystem::path(to),
                    shift_error
                );
            }
        }

        std::filesystem::rename(
            std::filesystem::path(log_path),
            std::filesystem::path(log_path + ".1"),
            shift_error
        );
        log_file.open(log_path, std::ios::app);

        if (!log_file) {
            throw std::runtime_error(
                "Cannot reopen log file: " + log_path
            );
        }
    };

    const int listener = ::socket(AF_INET, SOCK_STREAM, 0);

    if (listener < 0) {
        throw std::runtime_error("Cannot create socket");
    }

    int reuse = 1;
    ::setsockopt(
        listener,
        SOL_SOCKET,
        SO_REUSEADDR,
        &reuse,
        sizeof(reuse)
    );

    sockaddr_in address{};
    address.sin_family = AF_INET;
    address.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    address.sin_port = htons(static_cast<std::uint16_t>(port));

    if (
        ::bind(
            listener,
            reinterpret_cast<sockaddr*>(&address),
            sizeof(address)
        ) != 0
    ) {
        const int error_code = errno;
        ::close(listener);
        throw std::runtime_error(
            "Cannot bind 127.0.0.1:" +
            std::to_string(port) +
            " (" +
            std::strerror(error_code) +
            ")"
        );
    }

    if (::listen(listener, 16) != 0) {
        ::close(listener);
        throw std::runtime_error("Cannot listen");
    }

    sockaddr_in bound{};
    socklen_t bound_len = sizeof(bound);
    ::getsockname(
        listener,
        reinterpret_cast<sockaddr*>(&bound),
        &bound_len
    );
    const int actual_port = ntohs(bound.sin_port);

    std::cout
        << "LISTENING port=" << actual_port << std::endl;

    ::signal(SIGPIPE, SIG_IGN);

    {
        struct sigaction action{};
        action.sa_handler = handle_shutdown_signal;
        sigemptyset(&action.sa_mask);
        action.sa_flags = 0;
        ::sigaction(SIGTERM, &action, nullptr);
        ::sigaction(SIGINT, &action, nullptr);
    }

    while (!shutdown_requested) {
        sockaddr_in client{};
        socklen_t client_len = sizeof(client);
        const int fd = ::accept(
            listener,
            reinterpret_cast<sockaddr*>(&client),
            &client_len
        );

        if (fd < 0) {
            if (shutdown_requested) {
                break;
            }

            if (errno == EINTR) {
                continue;
            }

            break;
        }

        timeval timeout{5, 0};
        ::setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, &timeout, sizeof(timeout));
        ::setsockopt(fd, SOL_SOCKET, SO_SNDTIMEO, &timeout, sizeof(timeout));

        timeval idle_timeout{idle_timeout_seconds, 0};
        ::setsockopt(
            fd,
            SOL_SOCKET,
            SO_RCVTIMEO,
            &idle_timeout,
            sizeof(idle_timeout)
        );

        http_keep_alive_header =
            "timeout=" + std::to_string(idle_timeout_seconds) +
            ", max=" + std::to_string(max_requests_per_connection);

        bool reused_connection = false;
        bool connection_counted_reused = false;
        bool connection_open = true;
        int served_requests = 0;

        while (connection_open) {
            if (served_requests >= max_requests_per_connection) {
                break;
            }

            ++served_requests;
            const auto request_started = std::chrono::steady_clock::now();
            std::string response;

            try {
                response = handle_http_request(
                    router,
                    fd,
                    api_key,
                    default_decimals,
                    default_fuzzy,
                    default_synonyms,
                    reused_connection,
                    vault_path
                );
            } catch (const std::exception& error) {
                response = http_error(400, "Bad Request", error.what());
            }

            if (response.empty()) {
                break;
            }

            std::size_t sent = 0;

            while (sent < response.size()) {
                const ssize_t count = ::send(
                    fd,
                    response.data() + sent,
                    response.size() - sent,
                    0
                );

                if (count <= 0) {
                    break;
                }

                sent += static_cast<std::size_t>(count);
            }

            if (sent < response.size()) {
                break;
            }

            ++http_server_stats.requests_total;
            ++http_server_stats.requests_by_status[http_response_status];
            http_server_stats.bytes_sent_total += sent;

            if (reused_connection && !connection_counted_reused) {
                ++http_server_stats.keep_alive_connections;
                connection_counted_reused = true;
            }

            const auto elapsed_ms =
                std::chrono::duration_cast<std::chrono::microseconds>(
                    std::chrono::steady_clock::now() - request_started
                ).count() / 1000.0;

            if (quiet) {
                connection_open = http_keep_alive_requested;
                reused_connection = true;
                continue;
            }

            std::ostringstream line;

            if (log_json) {
                line
                    << "{\"id\":\""
                    << json_escape(
                        http_request_id.empty() ? "-" : http_request_id
                    )
                    << "\",\"method\":\""
                    << json_escape(
                        http_request_method.empty() ? "-" : http_request_method
                    )
                    << "\",\"path\":\""
                    << json_escape(
                        http_request_path.empty() ? "-" : http_request_path
                    )
                    << "\",\"status\":" << http_response_status
                    << ",\"duration_ms\":"
                    << std::fixed << std::setprecision(3) << elapsed_ms
                    << '}';
            } else {
                line
                    << "REQUEST id="
                    << (http_request_id.empty() ? "-" : http_request_id)
                    << " method="
                    << (http_request_method.empty() ? "-" : http_request_method)
                    << " path="
                    << (http_request_path.empty() ? "-" : http_request_path)
                    << " status=" << http_response_status
                    << " duration_ms="
                    << std::fixed << std::setprecision(3) << elapsed_ms;
            }

            if (log_file.is_open()) {
                rotate_log();
                log_file << line.str() << std::endl;
            } else {
                std::cerr << line.str() << std::endl;
            }

            connection_open = http_keep_alive_requested;
            reused_connection = true;
        }

        ::close(fd);
    }

    ::close(listener);
    return 0;
}
#endif

int parse_decimals_value(const std::string& text) {
    const Integer parsed = parse_integer(text);

    if (parsed < 0 || parsed > MAX_DECIMALS) {
        throw std::runtime_error(
            "Invalid decimals (0..6)"
        );
    }

    return static_cast<int>(parsed);
}

void usage() {
    std::cout
        << "Red Bean 1 v" << RB1_VERSION << " — FIFTEEN EXPERTS\n\n"

        << "Commands:\n"

        << "  rb1 version [--json]\n"

        << "  rb1 selftest\n"

        << "  rb1 train <train.txt> "
        << "<validation.txt> <candidate.rbn> [--json]\n"

        << "  rb1 upgrade <base.rbn> "
        << "<train.txt> <validation.txt> "
        << "<candidate.rbn> [--json]\n"

        << "  rb1 ask <model.rbn> "
        << "<instruction> [<numbers> | --from-file <path>] [--sentence] [--decimals N] [--round half-up|half-even|trunc] [--fuzzy] [--synonyms] [--json] [--expect <nilai>]\n"

        << "  rb1 repl <model.rbn> [--decimals N] [--round half-up|half-even|trunc] [--fuzzy] [--synonyms] [--sentence] [--json]\n"

        << "  rb1 explain <model.rbn> "
        << "<instruction> [--fuzzy] [--synonyms] [--json]\n"

        << "  rb1 image <model.rbn> "
        << "<instruction> <image.pbm> [--fuzzy] [--synonyms] [--json]\n"

        << "  rb1 stream <model.rbn> [--decimals N] [--fuzzy] [--synonyms] [--sentence] [--json]\n"

        << "  rb1 batch <model.rbn> [--from-file <path>] [--decimals N] [--round half-up|half-even|trunc] [--fuzzy] [--synonyms] [--expect] [--expect-file <path>] [--allow-beda N] [--csv] [--out <path>]\n"

        << "  rb1 eval <model.rbn> <dataset.txt> [--fuzzy] [--synonyms] [--json]\n"

        << "  rb1 inspect <model.rbn> [--json]\n"

        << "  rb1 rbn <file.rbn>\n"

        << "  rb1 parse <dataset.txt> [--json]\n"

        << "  rb1 fuzz <file.rbn> [--json]\n"

        << "  rb1 bench <model.rbn> [iterations] [--json]\n"

        << "  rb1 lut <model.rbn> [--json]\n"

        << "  rb1 serve <model.rbn> [--port N] [--api-key KEY] [--decimals N] [--fuzzy] [--synonyms] [--idle-timeout N] [--max-requests N] [--quiet] [--log-file PATH] [--log-format text|json] [--log-max-bytes N] [--log-keep N] [--vault PATH] [--record-facts PATH]\n"

        << "  rb1 pack <in.rbn> <out.rbn1> [--json] [--force]\n"

        << "  rb1 unpack <in.rbn1> <out.rbn> [--json] [--force]\n"

        << "  rb1 core <EXPERT> <numbers> [--decimals N] [--json]\n"

        << "  rb1 vault <vault.idx> [--json]\n"

        << "  rb1 vault add <vault.idx> <model> <EXPERT> [--json]\n"

        << "  rb1 vault derive <vault.idx> <train.txt> <validation.txt> <out.rbn> <EXPERT> [--json]\n"

        << "  rb1 vault ask <vault.idx> <instruction> [<numbers> | --from-file <path>] [--json] [--decimals N] [--round half-up|half-even|trunc] [--fuzzy] [--synonyms] [--record <facts.txt>] [--expect <nilai>]\n"

        << "  rb1 vault record <vault.idx> <facts.txt> <instruction> <numbers> [--json]\n"

        << "  rb1 vault record <vault.idx> <facts.txt> --batch [--json]\n"

        << "  rb1 vault record <vault.idx> <facts.txt> --from-file <path> [--json]\n"
        << "  rb1 vault facts <vault.idx> <facts.txt> [--json]\n"
        << "  rb1 vault compact <vault.idx> <facts.txt> [--json] [--check] [--out PATH]\n";
}

} // namespace rb1

int main(int argc, char** argv) {
    using namespace rb1;

    try {
        if (argc < 2) {
            usage();
            return 0;
        }

        const std::string_view first = argv[1];

        if (
            (first == "--help" || first == "-h") &&
            argc == 2
        ) {
            usage();
            return 0;
        }

        if (
            (first == "--version" || first == "-v") &&
            argc == 2
        ) {
            std::cout
                << "Red Bean 1 v"
                << RB1_VERSION
                << '\n';

            return 0;
        }

        const std::string command = argv[1];

        if (command == "version" && argc >= 2 && argc <= 3) {
            bool json = false;

            if (argc == 3) {
                if (std::string_view(argv[2]) == "--json") {
                    json = true;
                } else {
                    throw std::runtime_error(
                        "Unknown version option: " +
                        std::string(argv[2])
                    );
                }
            }

            if (json) {
                std::cout
                    << "{\"version\":\"" << RB1_VERSION
                    << "\",\"profiles\":[\"RB1_ROUTER_LAB_V1\",\"RB1W1\","
                    << "\"RB1W2\",\"RBN3CORE\"],\"runtime\":\"C++20 CPU\","
                    << "\"experts\":" << EXPERT_COUNT << "}\n";
                return 0;
            }

            std::cout
                << "Red Bean 1 v" << RB1_VERSION << "\n"
                << "Profiles: RB1_ROUTER_LAB_V1, RB1W1, RB1W2, RBN3CORE\n"
                << "Runtime: C++20 CPU\n"
                << "Experts: " << EXPERT_COUNT << "\n";

            return 0;
        }

        if (command == "selftest" && argc == 2) {
            selftest();
            return 0;
        }

        if (
            (command == "train" &&
                (argc == 5 || argc == 6)) ||
            (command == "upgrade" &&
                (argc == 6 || argc == 7))
        ) {
            const bool upgrading =
                command == "upgrade";

            const int offset = upgrading ? 1 : 0;
            const int plain_argc = upgrading ? 6 : 5;
            bool train_json = false;

            if (argc == plain_argc + 1) {
                if (std::string_view(argv[argc - 1]) == "--json") {
                    train_json = true;
                } else {
                    throw std::runtime_error(
                        "Unknown " + command + " option: " +
                        std::string(argv[argc - 1])
                    );
                }
            }

            const auto training =
                load_examples(argv[2 + offset]);

            const auto validation =
                load_examples(argv[3 + offset]);

            validate_holdout(training, validation);

            Router candidate = upgrading
                ? Router::load(argv[2])
                : Router{};

            Evaluation baseline;

            if (upgrading) {
                baseline = evaluate(candidate, validation);

                if (!train_json) {
                    std::cout << "BASELINE_EVALUATION\n";

                    print_evaluation(baseline);
                }
            }

            std::map<std::string, std::string> discovered;
            const std::size_t epochs =
                candidate.train(
                    training,
                    !train_json,
                    train_json ? &discovered : nullptr
                );

            const auto evaluation =
                evaluate(candidate, validation);

            if (!train_json) {
                std::cout << "CANDIDATE_EVALUATION\n";

                print_evaluation(evaluation);
            }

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

            if (train_json) {
                std::cout
                    << "{\"upgrading\":"
                    << (upgrading ? "true" : "false")
                    << ",\"epochs\":" << epochs
                    << ",\"discovered\":{";

                bool first = true;

                for (const auto& [instruction, expert] : discovered) {
                    if (!first) {
                        std::cout << ',';
                    }

                    first = false;
                    std::cout
                        << '"' << json_escape(instruction) << "\":\""
                        << json_escape(expert) << '"';
                }

                std::cout
                    << "},\"evaluation\":"
                    << evaluation_json(
                        evaluation,
                        false,
                        false
                    );

                if (upgrading) {
                    std::cout
                        << ",\"baseline\":"
                        << evaluation_json(
                            baseline,
                            false,
                            false
                        );
                }

                std::cout
                    << ",\"output\":\"" << json_escape(output) << '"'
                    << ",\"features\":" << candidate.feature_count()
                    << ",\"nonzero_weights\":"
                    << candidate.nonzero_weights()
                    << '}' << '\n';
            } else {
                std::cout
                    << "CANDIDATE_SAVED=" << output << '\n'
                    << "FEATURES="
                    << candidate.feature_count() << '\n'
                    << "NONZERO_WEIGHTS="
                    << candidate.nonzero_weights() << '\n';
            }

            return 0;
        }

        if (command == "ask" && argc >= 4) {
            const auto router = Router::load(argv[2]);
            const std::string instruction = argv[3];
            bool sentence = false;
            bool fuzzy = false;
            bool synonyms = false;
            bool json = false;
            int decimals = 0;
            bool has_expect = false;
            std::string expect_raw;
            std::string expect_norm;
            std::string numbers_arg;
            std::string from_file;
            RoundMode round_mode = RoundMode::HalfUp;
            int first_flag = 4;

            if (
                argc > 4 &&
                std::string_view(argv[4]).rfind("--", 0) != 0
            ) {
                numbers_arg = argv[4];
                first_flag = 5;
            }

            for (int i = first_flag; i < argc; ++i) {
                const std::string_view flag = argv[i];

                if (flag == "--sentence") {
                    sentence = true;
                } else if (flag == "--fuzzy") {
                    fuzzy = true;
                } else if (flag == "--synonyms") {
                    synonyms = true;
                } else if (flag == "--json") {
                    json = true;
                } else if (flag == "--decimals") {
                    if (i + 1 >= argc) {
                        throw std::runtime_error(
                            "Missing decimals value"
                        );
                    }

                    decimals = parse_decimals_value(argv[++i]);
                } else if (flag == "--expect") {
                    if (i + 1 >= argc) {
                        throw std::runtime_error(
                            "Missing expect value"
                        );
                    }

                    expect_raw = argv[++i];

                    if (!normalize_decimal_text(expect_raw, expect_norm)) {
                        throw std::runtime_error(
                            "Invalid expect value: " + expect_raw
                        );
                    }

                    has_expect = true;
                } else if (flag == "--from-file") {
                    if (i + 1 >= argc) {
                        throw std::runtime_error(
                            "Missing from-file path"
                        );
                    }

                    from_file = argv[++i];
                } else if (flag == "--round") {
                    if (i + 1 >= argc) {
                        throw std::runtime_error(
                            "Missing round mode"
                        );
                    }

                    round_mode = parse_round_mode(argv[++i]);
                } else {
                    throw std::runtime_error(
                        "Unknown ask option: " +
                        std::string(flag)
                    );
                }
            }

            if (!from_file.empty() && !numbers_arg.empty()) {
                throw std::runtime_error(
                    "Cannot combine numbers argument with --from-file"
                );
            }

            std::string numbers_text = numbers_arg;

            if (!from_file.empty()) {
                numbers_text = load_numbers_file(from_file);
            }

            if (numbers_text.empty()) {
                throw std::runtime_error(
                    "Missing numbers (or --from-file)"
                );
            }

            const ParsedInput input =
                parse_input_numbers(numbers_text, decimals);

            if (json) {
                std::string payload = answer_json(
                    router,
                    instruction,
                    input,
                    decimals,
                    fuzzy,
                    synonyms,
                    round_mode
                );

                if (!has_expect) {
                    std::cout << payload << '\n';
                    return 0;
                }

                const auto audit_decision =
                    router.predict_opt_in(instruction, fuzzy, synonyms);
                bool match = false;

                if (audit_decision.known) {
                    const std::string audit_result =
                        format_input_result(
                            static_cast<Expert>(audit_decision.expert),
                            input,
                            decimals,
                            round_mode
                        );
                    match = expect_matches(audit_result, expect_norm);
                }

                payload.pop_back();
                payload +=
                    ",\"expect\":\"" + json_escape(expect_raw) +
                    "\",\"match\":" + (match ? "true" : "false") + "}";
                std::cout << payload << '\n';
                return match ? 0 : 1;
            }

            const auto decision =
                router.predict_opt_in(instruction, fuzzy, synonyms);

            if (!decision.known) {
                std::cout << "UNKNOWN\n";

                if (has_expect) {
                    std::cout << "AUDIT=BEDA\n";
                    return 1;
                }

                return 0;
            }

            const Expert expert =
                static_cast<Expert>(decision.expert);
            const std::string result =
                format_input_result(expert, input, decimals, round_mode);

            std::cout
                << "EXPERT=" << EXPERT_NAMES[decision.expert]
                << " RESULT=" << result
                << " ROUTER_MARGIN=" << decision.margin;

            if (sentence) {
                std::cout
                    << "\nSENTENCE="
                    << format_sentence(
                        expert,
                        input.values,
                        result,
                        input.has_decimal ? decimals : 0
                    );
            }

            std::cout << '\n';

            if (has_expect) {
                const bool match = expect_matches(result, expect_norm);
                std::cout
                    << (match ? "AUDIT=COCOK\n" : "AUDIT=BEDA\n");
                return match ? 0 : 1;
            }

            return 0;
        }

        if (command == "repl" && argc >= 3) {
            const auto router = Router::load(argv[2]);
            bool sentence = false;
            bool fuzzy = false;
            bool synonyms = false;
            bool json = false;
            int decimals = 0;
            RoundMode round_mode = RoundMode::HalfUp;

            for (int i = 3; i < argc; ++i) {
                const std::string_view flag = argv[i];

                if (flag == "--sentence") {
                    sentence = true;
                } else if (flag == "--fuzzy") {
                    fuzzy = true;
                } else if (flag == "--synonyms") {
                    synonyms = true;
                } else if (flag == "--json") {
                    json = true;
                } else if (flag == "--decimals") {
                    if (i + 1 >= argc) {
                        throw std::runtime_error("Missing decimals value");
                    }

                    decimals = parse_decimals_value(argv[++i]);
                } else if (flag == "--round") {
                    if (i + 1 >= argc) {
                        throw std::runtime_error("Missing round mode");
                    }

                    round_mode = parse_round_mode(argv[++i]);
                } else {
                    throw std::runtime_error(
                        "Unknown repl option: " + std::string(flag)
                    );
                }
            }

            auto trim_text = [](const std::string& value) {
                const size_t b = value.find_first_not_of(" \t");

                if (b == std::string::npos) {
                    return std::string();
                }

                const size_t e = value.find_last_not_of(" \t");
                return value.substr(b, e - b + 1);
            };

            std::string line;
            long lines = 0;
            long answered = 0;
            long unknown = 0;
            long errors = 0;

            while (std::getline(std::cin, line)) {
                if (!line.empty() && line.back() == '\r') {
                    line.pop_back();
                }

                const std::string trimmed = trim_text(line);

                if (trimmed.empty() || trimmed[0] == '#') {
                    continue;
                }

                if (
                    trimmed == "keluar" || trimmed == "exit" ||
                    trimmed == "quit"
                ) {
                    break;
                }

                ++lines;

                const size_t bar = trimmed.find('|');

                if (bar == std::string::npos) {
                    ++errors;

                    if (json) {
                        std::cout
                            << "{\"error\":\"format: instruksi | angka\"}\n";
                    } else {
                        std::cout
                            << "ERROR: format: instruksi | angka\n";
                    }

                    continue;
                }

                const std::string instruction =
                    trim_text(trimmed.substr(0, bar));
                const std::string numbers_text =
                    trim_text(trimmed.substr(bar + 1));

                try {
                    if (instruction.empty() || numbers_text.empty()) {
                        throw std::runtime_error(
                            "instruksi dan angka wajib diisi"
                        );
                    }

                    const ParsedInput input =
                        parse_input_numbers(numbers_text, decimals);
                    const auto decision =
                        router.predict_opt_in(instruction, fuzzy, synonyms);

                    if (json) {
                        std::cout
                            << answer_json(
                                router,
                                instruction,
                                input,
                                decimals,
                                fuzzy,
                                synonyms,
                                round_mode
                            )
                            << '\n';
                    } else if (!decision.known) {
                        std::cout << "UNKNOWN\n";
                    } else {
                        const Expert expert =
                            static_cast<Expert>(decision.expert);
                        const std::string result =
                            format_input_result(
                                expert,
                                input,
                                decimals,
                                round_mode
                            );
                        std::cout
                            << "EXPERT=" << EXPERT_NAMES[decision.expert]
                            << " RESULT=" << result
                            << " ROUTER_MARGIN=" << decision.margin;

                        if (sentence) {
                            std::cout
                                << "\nSENTENCE="
                                << format_sentence(
                                    expert,
                                    input.values,
                                    result,
                                    input.has_decimal ? decimals : 0
                                );
                        }

                        std::cout << '\n';
                    }

                    if (decision.known) {
                        ++answered;
                    } else {
                        ++unknown;
                    }
                } catch (const std::exception& ex) {
                    ++errors;

                    if (json) {
                        std::cout
                            << "{\"error\":\"" << json_escape(ex.what())
                            << "\"}\n";
                    } else {
                        std::cout << "ERROR: " << ex.what() << '\n';
                    }
                }
            }

            std::cerr
                << "REPL_DONE lines=" << lines
                << " answered=" << answered
                << " unknown=" << unknown
                << " errors=" << errors << '\n';
            return 0;
        }

        if (command == "explain" && argc >= 4) {
            const auto router = Router::load(argv[2]);
            const std::string instruction = argv[3];
            bool fuzzy = false;
            bool synonyms = false;
            bool json = false;

            for (int i = 4; i < argc; ++i) {
                const std::string_view flag = argv[i];

                if (flag == "--fuzzy") {
                    fuzzy = true;
                } else if (flag == "--synonyms") {
                    synonyms = true;
                } else if (flag == "--json") {
                    json = true;
                } else {
                    throw std::runtime_error(
                        "Unknown explain option: " +
                        std::string(flag)
                    );
                }
            }

            const auto explanation =
                router.explain(instruction, fuzzy, synonyms);

            if (json) {
                std::cout << explanation_json(explanation) << '\n';
                return 0;
            }

            for (const auto& token : explanation.tokens) {
                std::cout
                    << "TOKEN=" << token.raw
                    << " NORMALIZED=" << token.normalized
                    << " FEATURE="
                    << (token.feature.empty() ? "-" : token.feature)
                    << '\n';
            }

            std::cout << "FEATURES=";
            bool first = true;

            for (const auto& feature : explanation.features) {
                if (!first) {
                    std::cout << ',';
                }

                std::cout << feature;
                first = false;
            }

            std::cout << '\n' << "SCORES=";

            for (std::size_t i = 0; i < EXPERT_COUNT; ++i) {
                if (i > 0) {
                    std::cout << ' ';
                }

                std::cout
                    << EXPERT_NAMES[i]
                    << ':'
                    << explanation.scores[i];
            }

            std::cout << '\n';

            if (explanation.decision.known) {
                std::cout
                    << "EXPERT="
                    << EXPERT_NAMES[explanation.decision.expert]
                    << " MARGIN="
                    << explanation.decision.margin
                    << " KNOWN=1\n";
            } else {
                std::cout << "EXPERT=NONE MARGIN=0 KNOWN=0\n";
            }

            return 0;
        }

        if (command == "image" && argc >= 5) {
            const auto router = Router::load(argv[2]);
            bool fuzzy = false;
            bool synonyms = false;
            bool json = false;

            for (int i = 5; i < argc; ++i) {
                const std::string_view flag = argv[i];

                if (flag == "--fuzzy") {
                    fuzzy = true;
                } else if (flag == "--synonyms") {
                    synonyms = true;
                } else if (flag == "--json") {
                    json = true;
                } else {
                    throw std::runtime_error(
                        "Unknown image option: " +
                        std::string(flag)
                    );
                }
            }

            if (json) {
                ParsedInput input;
                input.values = load_pbm(argv[4]);
                std::cout
                    << answer_json(
                        router,
                        argv[3],
                        input,
                        0,
                        fuzzy,
                        synonyms
                    )
                    << '\n';
            } else {
                infer(
                    router,
                    argv[3],
                    load_pbm(argv[4]),
                    0,
                    fuzzy,
                    synonyms
                );
            }

            return 0;
        }

        if (command == "stream" && argc >= 3) {
            const auto router = Router::load(argv[2]);
            int decimals = 0;
            bool fuzzy = false;
            bool synonyms = false;
            bool sentence = false;
            bool json = false;

            for (int i = 3; i < argc; ++i) {
                const std::string_view flag = argv[i];

                if (flag == "--decimals" && i + 1 < argc) {
                    decimals = parse_decimals_value(argv[++i]);
                } else if (flag == "--fuzzy") {
                    fuzzy = true;
                } else if (flag == "--synonyms") {
                    synonyms = true;
                } else if (flag == "--sentence") {
                    sentence = true;
                } else if (flag == "--json") {
                    json = true;
                } else {
                    throw std::runtime_error(
                        "Unknown stream option: " +
                        std::string(flag)
                    );
                }
            }

            std::string line;

            while (read_bounded_line(std::cin, line)) {
                try {
                    const auto prompt =
                        parse_prompt_line(line, decimals);
                    ParsedInput input;
                    input.values = prompt.values;
                    input.has_decimal = prompt.has_decimal;

                    if (json) {
                        std::cout
                            << answer_json(
                                router,
                                prompt.instruction,
                                input,
                                decimals,
                                fuzzy,
                                synonyms
                            )
                            << '\n';
                    } else if (sentence) {
                        infer_input_sentence(
                            router,
                            prompt.instruction,
                            input,
                            decimals,
                            fuzzy,
                            synonyms
                        );
                    } else {
                        infer_input(
                            router,
                            prompt.instruction,
                            input,
                            decimals,
                            fuzzy,
                            synonyms
                        );
                    }
                } catch (const std::exception& error) {
                    if (json) {
                        std::cout
                            << "{\"error\":\""
                            << json_escape(error.what())
                            << "\"}\n";
                    } else {
                        std::cout
                            << "ERROR="
                            << error.what()
                            << '\n';
                    }
                }

                std::cout.flush();
            }

            return 0;
        }

        if (command == "batch" && argc >= 3) {
            const auto router = Router::load(argv[2]);
            int decimals = 0;
            bool fuzzy = false;
            bool synonyms = false;
            bool audit = false;
            bool csv = false;
            std::string out_path;
            std::string expect_file;
            std::string from_file;
            long long allow_beda = 0;
            bool allow_beda_set = false;
            RoundMode round_mode = RoundMode::HalfUp;

            for (int i = 3; i < argc; ++i) {
                const std::string_view flag = argv[i];

                if (flag == "--decimals" && i + 1 < argc) {
                    decimals = parse_decimals_value(argv[++i]);
                } else if (flag == "--fuzzy") {
                    fuzzy = true;
                } else if (flag == "--synonyms") {
                    synonyms = true;
                } else if (flag == "--csv") {
                    csv = true;
                } else if (flag == "--out") {
                    if (i + 1 >= argc) {
                        throw std::runtime_error(
                            "Missing out path"
                        );
                    }

                    out_path = argv[++i];

                    if (out_path.empty()) {
                        throw std::runtime_error(
                            "Missing out path"
                        );
                    }
                } else if (flag == "--expect") {
                    audit = true;
                } else if (flag == "--expect-file") {
                    if (i + 1 >= argc) {
                        throw std::runtime_error(
                            "Missing expect-file path"
                        );
                    }

                    expect_file = argv[++i];
                    audit = true;
                } else if (flag == "--from-file") {
                    if (i + 1 >= argc) {
                        throw std::runtime_error(
                            "Missing from-file path"
                        );
                    }

                    from_file = argv[++i];

                    if (from_file.empty()) {
                        throw std::runtime_error(
                            "Missing from-file path"
                        );
                    }
                } else if (flag == "--allow-beda") {
                    if (i + 1 >= argc) {
                        throw std::runtime_error(
                            "Missing allow-beda value"
                        );
                    }

                    const Integer parsed = parse_integer(argv[++i]);

                    if (parsed < 0 || parsed > 1000000) {
                        throw std::runtime_error(
                            "Invalid allow-beda (0..1000000)"
                        );
                    }

                    allow_beda = static_cast<long long>(parsed);
                    allow_beda_set = true;
                } else if (flag == "--round") {
                    if (i + 1 >= argc) {
                        throw std::runtime_error(
                            "Missing round mode"
                        );
                    }

                    round_mode = parse_round_mode(argv[++i]);
                } else {
                    throw std::runtime_error(
                        "Unknown batch option: " +
                        std::string(flag)
                    );
                }
            }

            if (!out_path.empty() && !csv) {
                throw std::runtime_error(
                    "--out requires --csv"
                );
            }

            if (allow_beda_set && !audit) {
                throw std::runtime_error(
                    "--allow-beda requires --expect or --expect-file"
                );
            }

            if (!from_file.empty() && !expect_file.empty()) {
                throw std::runtime_error(
                    "Cannot combine --from-file with --expect-file"
                );
            }

            std::ifstream from_input;

            if (!from_file.empty()) {
                from_input.open(from_file);

                if (!from_input) {
                    throw std::runtime_error(
                        "Cannot open from-file: " + from_file
                    );
                }
            }

            std::ifstream audit_input;

            if (!expect_file.empty()) {
                audit_input.open(expect_file);

                if (!audit_input) {
                    throw std::runtime_error(
                        "Cannot open expect file: " + expect_file
                    );
                }
            }

            std::ofstream csv_out;

            if (!out_path.empty()) {
                csv_out.open(out_path, std::ios::out | std::ios::trunc);

                if (!csv_out) {
                    throw std::runtime_error(
                        "Cannot open out file: " + out_path
                    );
                }
            }

            std::ostream& csv_stream =
                out_path.empty()
                    ? std::cout
                    : csv_out;

            std::istream& source =
                !from_file.empty()
                    ? from_input
                    : (expect_file.empty()
                        ? std::cin
                        : audit_input);
            std::string line;
            long long audit_total = 0;
            long long audit_cocok = 0;
            long long audit_beda = 0;

            if (csv) {
                csv_stream
                    << "instruksi,angka,harapan,hasil,status\n";
            }

            while (read_bounded_line(source, line)) {
                std::string csv_instruction;
                std::string csv_numbers;
                std::string csv_expect;

                try {
                    std::string expect_raw;
                    std::string expect_norm;
                    bool has_expect = false;
                    std::string prompt_line = line;

                    if (audit) {
                        const auto last_separator = line.rfind('|');

                        if (
                            last_separator == std::string::npos ||
                            line.find('|') == last_separator
                        ) {
                            if (csv) {
                                split_pipe_parts(
                                    line,
                                    csv_instruction,
                                    csv_numbers
                                );
                            }

                            throw std::runtime_error(
                                "Missing expect value"
                            );
                        }

                        expect_raw = trim(
                            line.substr(last_separator + 1)
                        );
                        prompt_line = line.substr(0, last_separator);

                        if (csv) {
                            split_pipe_parts(
                                prompt_line,
                                csv_instruction,
                                csv_numbers
                            );
                            csv_expect = expect_raw;
                        }

                        if (!normalize_decimal_text(expect_raw, expect_norm)) {
                            throw std::runtime_error(
                                "Invalid expect value: " + expect_raw
                            );
                        }

                        has_expect = true;
                    } else if (csv) {
                        split_pipe_parts(
                            line,
                            csv_instruction,
                            csv_numbers
                        );
                    }

                    const auto prompt =
                        parse_prompt_line(prompt_line, decimals);
                    ParsedInput input;
                    input.values = prompt.values;
                    input.has_decimal = prompt.has_decimal;

                    if (csv) {
                        const auto decision =
                            router.predict_opt_in(
                                prompt.instruction,
                                fuzzy,
                                synonyms
                            );
                        std::string result;
                        std::string status;

                        if (!decision.known) {
                            status = audit ? "BEDA" : "UNKNOWN";

                            if (audit) {
                                audit_total++;
                                audit_beda++;
                            }
                        } else {
                            result = format_input_result(
                                static_cast<Expert>(decision.expert),
                                input,
                                decimals,
                                round_mode
                            );

                            if (!audit) {
                                status = "OK";
                            } else {
                                const bool match =
                                    expect_matches(result, expect_norm);
                                status = match ? "COCOK" : "BEDA";
                                audit_total++;

                                if (match) {
                                    audit_cocok++;
                                } else {
                                    audit_beda++;
                                }
                            }
                        }

                        csv_stream
                            << csv_field(csv_instruction) << ','
                            << csv_field(csv_numbers) << ','
                            << csv_field(csv_expect) << ','
                            << csv_field(result) << ','
                            << csv_field(status) << '\n';
                        csv_stream.flush();
                        continue;
                    }

                    std::string payload = answer_json(
                        router,
                        prompt.instruction,
                        input,
                        decimals,
                        fuzzy,
                        synonyms,
                        round_mode
                    );

                    if (!has_expect) {
                        std::cout << payload << '\n';
                    } else {
                        const auto decision =
                            router.predict_opt_in(
                                prompt.instruction,
                                fuzzy,
                                synonyms
                            );
                        bool match = false;

                        if (decision.known) {
                            const std::string result =
                                format_input_result(
                                    static_cast<Expert>(decision.expert),
                                    input,
                                    decimals,
                                    round_mode
                                );
                            match = expect_matches(result, expect_norm);
                        }

                        payload.pop_back();
                        payload +=
                            ",\"expect\":\"" + json_escape(expect_raw) +
                            "\",\"match\":" +
                            (match ? "true" : "false") + "}";
                        std::cout << payload << '\n';

                        audit_total++;

                        if (match) {
                            audit_cocok++;
                        } else {
                            audit_beda++;
                        }
                    }
                } catch (const std::exception& error) {
                    if (csv) {
                        csv_stream
                            << csv_field(csv_instruction) << ','
                            << csv_field(csv_numbers) << ','
                            << csv_field(csv_expect) << ','
                            << ',' << csv_field(
                                std::string("ERROR: ") + error.what()
                            ) << '\n';
                    } else {
                        std::cout
                            << "{\"error\":\""
                            << json_escape(error.what())
                            << "\"}\n";
                    }

                    if (audit) {
                        audit_total++;
                        audit_beda++;
                    }
                }

                std::cout.flush();
            }

            if (audit) {
                std::cerr
                    << "BATCH_AUDIT total=" << audit_total
                    << " cocok=" << audit_cocok
                    << " beda=" << audit_beda
                    << '\n';
                std::cerr
                    << "BATCH_AUDIT_JSON {\"total\":"
                    << audit_total
                    << ",\"cocok\":" << audit_cocok
                    << ",\"beda\":" << audit_beda
                    << "}\n";

                return audit_beda <= allow_beda ? 0 : 1;
            }

            return 0;
        }

        if (command == "eval" && argc >= 4) {
            const auto router = Router::load(argv[2]);
            const auto dataset = load_examples(argv[3]);
            bool fuzzy = false;
            bool synonyms = false;
            bool json = false;

            for (int i = 4; i < argc; ++i) {
                const std::string_view flag = argv[i];

                if (flag == "--fuzzy") {
                    fuzzy = true;
                } else if (flag == "--synonyms") {
                    synonyms = true;
                } else if (flag == "--json") {
                    json = true;
                } else {
                    throw std::runtime_error(
                        "Unknown eval option: " +
                        std::string(flag)
                    );
                }
            }

            const auto result =
                evaluate(router, dataset, fuzzy, synonyms);

            if (json) {
                print_evaluation_json(result, fuzzy, synonyms);
            } else {
                print_evaluation(result);
            }

            return result.correct == result.total
                ? 0
                : 2;
        }

        if (
            (command == "inspect" || command == "rbn") &&
            argc >= 3
        ) {
            bool json = false;

            for (int i = 3; i < argc; ++i) {
                const std::string_view flag = argv[i];

                if (flag == "--json") {
                    json = true;
                } else {
                    throw std::runtime_error(
                        "Unknown inspect option: " +
                        std::string(flag)
                    );
                }
            }

            const auto document =
                RbnReader::read_file(argv[2]);

            if (json) {
                print_manifest_json(document);
            } else {
                print_manifest(document);
            }

            return 0;
        }

        if (command == "parse" && (argc == 3 || argc == 4)) {
            bool parse_json = false;

            if (argc == 4) {
                if (std::string_view(argv[3]) == "--json") {
                    parse_json = true;
                } else {
                    throw std::runtime_error(
                        "Unknown parse option: " +
                        std::string(argv[3])
                    );
                }
            }

            const auto records =
                load_challenge_records(argv[2]);

            for (
                std::size_t i = 0;
                i < records.size();
                ++i
            ) {
                const auto& record = records[i];
                const std::string_view label =
                    record.expert_label
                        ? EXPERT_NAMES[*record.expert_label]
                        : std::string_view("NONE");

                if (parse_json) {
                    std::cout
                        << "{\"record\":" << (i + 1)
                        << ",\"tokens\":[";

                    bool first_token = true;

                    for (const auto& token : record.tokens) {
                        if (!first_token) {
                            std::cout << ',';
                        }

                        first_token = false;
                        std::cout
                            << '"' << json_escape(token) << '"';
                    }

                    std::cout
                        << "],\"image\":"
                        << (record.image ? "true" : "false")
                        << ",\"values\":" << record.values.size()
                        << ",\"rows\":" << record.image_rows.size()
                        << ",\"expected\":" << record.expected
                        << ",\"label\":\"" << label << '"'
                        << '}' << '\n';
                    continue;
                }

                std::string tokens;

                for (const auto& token : record.tokens) {
                    if (!tokens.empty()) {
                        tokens += ',';
                    }

                    tokens += token;
                }

                std::cout
                    << "RECORD=" << (i + 1)
                    << " TOKENS=" << tokens
                    << " IMAGE=" << (record.image ? 1 : 0)
                    << " VALUES=" << record.values.size()
                    << " ROWS=" << record.image_rows.size()
                    << " EXPECTED=" << record.expected
                    << " LABEL=" << label
                    << '\n';
            }

            return 0;
        }

        if (command == "bench" && argc >= 3 && argc <= 5) {
            bool bench_json = false;
            bool has_iterations = false;
            long long iterations = 200000;

            for (int i = 3; i < argc; ++i) {
                const std::string_view flag = argv[i];

                if (flag == "--json") {
                    bench_json = true;
                } else if (!has_iterations) {
                    const Integer parsed = parse_integer(argv[i]);

                    if (parsed <= 0 || parsed > 100000000) {
                        throw std::runtime_error(
                            "Invalid bench iteration count"
                        );
                    }

                    iterations = parsed;
                    has_iterations = true;
                } else {
                    throw std::runtime_error(
                        "Unknown bench option: " +
                        std::string(flag)
                    );
                }
            }

            const auto router = Router::load(argv[2]);
            const auto summary = run_bench(router, iterations);

            if (bench_json) {
                print_bench_json(summary);
            } else {
                print_bench_text(summary);
            }

            return 0;
        }

        if (command == "lut" && (argc == 3 || argc == 4)) {
            bool lut_json = false;

            if (argc == 4) {
                if (std::string_view(argv[3]) == "--json") {
                    lut_json = true;
                } else {
                    throw std::runtime_error(
                        "Unknown lut option: " +
                        std::string(argv[3])
                    );
                }
            }

            const auto router = Router::load(argv[2]);
            const auto summary = synthesize_lut(router);

            if (lut_json) {
                print_lut_json(summary);
            } else {
                print_lut(summary);
            }

            return 0;
        }

        if (command == "fuzz" && (argc == 3 || argc == 4)) {
            bool fuzz_json = false;

            if (argc == 4) {
                if (std::string_view(argv[3]) == "--json") {
                    fuzz_json = true;
                } else {
                    throw std::runtime_error(
                        "Unknown fuzz option: " +
                        std::string(argv[3])
                    );
                }
            }

            const auto bytes = read_file_bytes(
                argv[2],
                MAX_DATA_BYTES
            );

            const auto result = fuzz_rbn_bytes(bytes);

            if (fuzz_json) {
                std::cout
                    << "{\"ok\":true"
                    << ",\"mutations\":" << result.mutations
                    << ",\"accepted\":" << result.accepted
                    << ",\"rejected\":" << result.rejected
                    << '}' << '\n';
            } else {
                std::cout
                    << "FUZZ_OK mutations=" << result.mutations
                    << " accepted=" << result.accepted
                    << " rejected=" << result.rejected
                    << '\n';
            }

            return 0;
        }

        if (
            command == "pack" &&
            (argc >= 4 && argc <= 6)
        ) {
            bool pack_json = false;
            bool pack_force = false;

            for (int i = 4; i < argc; ++i) {
                const std::string_view flag = argv[i];

                if (flag == "--json") {
                    pack_json = true;
                } else if (flag == "--force") {
                    pack_force = true;
                } else {
                    throw std::runtime_error(
                        "Unknown pack option: " +
                        std::string(flag)
                    );
                }
            }

            const auto router = Router::load(argv[2]);

            router.save_packed(argv[3], pack_force);

            const auto bytes = std::filesystem::file_size(
                std::filesystem::path(argv[3])
            );

            if (pack_json) {
                std::cout
                    << "{\"packed\":\""
                    << json_escape(argv[3])
                    << "\",\"profile\":\"RB1W2\""
                    << ",\"bytes\":" << bytes
                    << '}' << '\n';
            } else {
                std::cout
                    << "PACKED=" << argv[3] << '\n'
                    << "PROFILE=RB1W2\n";
            }

            return 0;
        }

        if (
            command == "unpack" &&
            (argc >= 4 && argc <= 6)
        ) {
            bool unpack_json = false;
            bool unpack_force = false;

            for (int i = 4; i < argc; ++i) {
                const std::string_view flag = argv[i];

                if (flag == "--json") {
                    unpack_json = true;
                } else if (flag == "--force") {
                    unpack_force = true;
                } else {
                    throw std::runtime_error(
                        "Unknown unpack option: " +
                        std::string(flag)
                    );
                }
            }

            const auto router = Router::load(argv[2]);

            router.save(argv[3], unpack_force);

            const auto bytes = std::filesystem::file_size(
                std::filesystem::path(argv[3])
            );

            if (unpack_json) {
                std::cout
                    << "{\"unpacked\":\""
                    << json_escape(argv[3])
                    << "\",\"profile\":\"RB1_ROUTER_LAB_V1\""
                    << ",\"bytes\":" << bytes
                    << '}' << '\n';
            } else {
                std::cout
                    << "UNPACKED=" << argv[3] << '\n'
                    << "PROFILE=RB1_ROUTER_LAB_V1\n";
            }

            return 0;
        }

        if (command == "serve" && argc >= 3) {
#if defined(_WIN32)
            (void)argv;
            throw std::runtime_error(
                "serve is not supported on this platform"
            );
#else
            const auto router = Router::load(argv[2]);
            int port = 8080;
            int default_decimals = 0;
            bool default_fuzzy = false;
            bool default_synonyms = false;
            std::string api_key;
            int idle_timeout_seconds =
                SERVE_DEFAULT_IDLE_TIMEOUT_SECONDS;
            int max_requests_per_connection =
                SERVE_DEFAULT_MAX_REQUESTS;
            bool quiet = false;
            bool log_json = false;
            std::string log_path;
            std::string vault_path;
            std::string record_facts_path;
            std::size_t log_max_bytes = 0;
            int log_keep = 3;

            for (int i = 3; i < argc; ++i) {
                const std::string flag = argv[i];

                if (flag == "--port" && i + 1 < argc) {
                    const Integer parsed =
                        parse_integer(argv[++i]);

                    if (parsed < 0 || parsed > 65535) {
                        throw std::runtime_error(
                            "Invalid port"
                        );
                    }

                    port = static_cast<int>(parsed);
                } else if (
                    flag == "--api-key" &&
                    i + 1 < argc
                ) {
                    api_key = argv[++i];

                    if (api_key.empty()) {
                        throw std::runtime_error(
                            "Empty API key"
                        );
                    }
                } else if (
                    flag == "--decimals" &&
                    i + 1 < argc
                ) {
                    default_decimals =
                        parse_decimals_value(argv[++i]);
                } else if (flag == "--fuzzy") {
                    default_fuzzy = true;
                } else if (flag == "--synonyms") {
                    default_synonyms = true;
                } else if (
                    flag == "--idle-timeout" && i + 1 < argc
                ) {
                    const Integer parsed = parse_integer(argv[++i]);

                    if (parsed < 1 || parsed > 3600) {
                        throw std::runtime_error(
                            "Invalid idle timeout (1..3600)"
                        );
                    }

                    idle_timeout_seconds =
                        static_cast<int>(parsed);
                } else if (flag == "--vault" && i + 1 < argc) {
                    vault_path = argv[++i];

                    if (vault_path.empty()) {
                        throw std::runtime_error(
                            "Empty vault path"
                        );
                    }
                } else if (
                    flag == "--record-facts" &&
                    i + 1 < argc
                ) {
                    record_facts_path = argv[++i];

                    if (record_facts_path.empty()) {
                        throw std::runtime_error(
                            "Empty record facts path"
                        );
                    }
                } else if (flag == "--quiet") {
                    quiet = true;
                } else if (flag == "--log-format" && i + 1 < argc) {
                    const std::string value = argv[++i];

                    if (value == "text") {
                        log_json = false;
                    } else if (value == "json") {
                        log_json = true;
                    } else {
                        throw std::runtime_error(
                            "Unknown log format: " + value +
                            " (text|json)"
                        );
                    }
                } else if (flag == "--log-file" && i + 1 < argc) {
                    log_path = argv[++i];

                    if (log_path.empty()) {
                        throw std::runtime_error(
                            "Empty log file path"
                        );
                    }
                } else if (
                    flag == "--log-max-bytes" && i + 1 < argc
                ) {
                    const Integer parsed = parse_integer(argv[++i]);

                    if (parsed < 0 || parsed > 1073741824) {
                        throw std::runtime_error(
                            "Invalid log max bytes (0..1073741824)"
                        );
                    }

                    log_max_bytes = static_cast<std::size_t>(parsed);
                } else if (flag == "--log-keep" && i + 1 < argc) {
                    const Integer parsed = parse_integer(argv[++i]);

                    if (parsed < 1 || parsed > 100) {
                        throw std::runtime_error(
                            "Invalid log keep (1..100)"
                        );
                    }

                    log_keep = static_cast<int>(parsed);
                } else if (
                    flag == "--max-requests" && i + 1 < argc
                ) {
                    const Integer parsed = parse_integer(argv[++i]);

                    if (parsed < 1 || parsed > 1000000) {
                        throw std::runtime_error(
                            "Invalid max requests (1..1000000)"
                        );
                    }

                    max_requests_per_connection =
                        static_cast<int>(parsed);
                } else {
                    throw std::runtime_error(
                        "Unknown serve option: " + flag
                    );
                }
            }

            if (!record_facts_path.empty() && vault_path.empty()) {
                throw std::runtime_error(
                    "record-facts requires --vault"
                );
            }

            g_serve_record_facts = record_facts_path;

            return serve_http(
                router,
                port,
                api_key,
                default_decimals,
                default_fuzzy,
                default_synonyms,
                idle_timeout_seconds,
                max_requests_per_connection,
                quiet,
                log_path,
                log_json,
                log_max_bytes,
                log_keep,
                vault_path
            );
#endif
        }

        if (
            command == "vault" &&
            argc >= 3 &&
            std::string_view(argv[2]) == "ask"
        ) {
            if (argc < 5) {
                throw std::runtime_error(
                    "Usage: rb1 vault ask <vault.idx> <instruction> [<numbers> | --from-file <path>] [--json] [--decimals N] [--round half-up|half-even|trunc] [--fuzzy] [--synonyms] [--record <facts.txt>] [--expect <nilai>]"
                );
            }

            const std::string instruction = argv[4];
            bool vault_json = false;
            bool fuzzy = false;
            bool synonyms = false;
            int decimals = 0;
            std::string record_path;
            bool has_expect = false;
            std::string expect_raw;
            std::string expect_norm;
            std::string numbers_arg;
            std::string from_file;
            RoundMode round_mode = RoundMode::HalfUp;
            int first_flag = 5;

            if (
                argc > 5 &&
                std::string_view(argv[5]).rfind("--", 0) != 0
            ) {
                numbers_arg = argv[5];
                first_flag = 6;
            }

            for (int i = first_flag; i < argc; ++i) {
                const std::string_view flag = argv[i];

                if (flag == "--from-file") {
                    if (i + 1 >= argc) {
                        throw std::runtime_error(
                            "Missing from-file path"
                        );
                    }

                    from_file = argv[++i];
                } else if (flag == "--json") {
                    vault_json = true;
                } else if (flag == "--fuzzy") {
                    fuzzy = true;
                } else if (flag == "--synonyms") {
                    synonyms = true;
                } else if (flag == "--decimals") {
                    if (i + 1 >= argc) {
                        throw std::runtime_error(
                            "Missing decimals value"
                        );
                    }

                    decimals = parse_decimals_value(argv[++i]);
                } else if (flag == "--round") {
                    if (i + 1 >= argc) {
                        throw std::runtime_error(
                            "Missing round mode"
                        );
                    }

                    round_mode = parse_round_mode(argv[++i]);
                } else if (flag == "--expect") {
                    if (i + 1 >= argc) {
                        throw std::runtime_error(
                            "Missing expect value"
                        );
                    }

                    expect_raw = argv[++i];

                    if (!normalize_decimal_text(expect_raw, expect_norm)) {
                        throw std::runtime_error(
                            "Invalid expect value: " + expect_raw
                        );
                    }

                    has_expect = true;
                } else if (flag == "--record") {
                    if (i + 1 >= argc) {
                        throw std::runtime_error(
                            "Missing record facts file"
                        );
                    }

                    record_path = argv[++i];

                    if (record_path.empty()) {
                        throw std::runtime_error(
                            "Missing record facts file"
                        );
                    }
                } else {
                    throw std::runtime_error(
                        "Unknown vault option: " +
                        std::string(flag)
                    );
                }
            }

            if (!from_file.empty() && !numbers_arg.empty()) {
                throw std::runtime_error(
                    "Cannot combine numbers argument with --from-file"
                );
            }

            std::string numbers_text = numbers_arg;

            if (!from_file.empty()) {
                numbers_text = load_numbers_file(from_file);
            }

            if (numbers_text.empty()) {
                throw std::runtime_error(
                    "Missing numbers (or --from-file)"
                );
            }

            if (!record_path.empty() && decimals != 0) {
                throw std::runtime_error(
                    "Cannot combine --record with --decimals"
                );
            }

            const ParsedInput input =
                parse_input_numbers(numbers_text, decimals);
            const VaultAnswer answer = vault_ask(
                argv[3],
                instruction,
                input,
                decimals,
                fuzzy,
                synonyms,
                round_mode
            );

            if (!record_path.empty() && answer.known) {
                record_vault_facts(
                    argv[3],
                    record_path,
                    {{instruction, numbers_text}}
                );
            }

            if (vault_json) {
                std::cout
                    << vault_answer_json(
                        answer,
                        has_expect,
                        expect_raw,
                        expect_norm
                    )
                    << '\n';

                if (!has_expect) {
                    return 0;
                }

                const bool match =
                    answer.known &&
                    expect_matches(answer.result, expect_norm);
                return match ? 0 : 1;
            }

            if (!answer.known) {
                std::cout << "UNKNOWN\n";

                if (has_expect) {
                    std::cout << "AUDIT=BEDA\n";
                    return 1;
                }

                return 0;
            }

            std::cout
                << "EXPERT=" << answer.expert
                << " RESULT=" << answer.result
                << " ROUTER_MARGIN=" << answer.margin
                << " SOURCE=" << answer.source
                << '\n';

            if (has_expect) {
                const bool match =
                    expect_matches(answer.result, expect_norm);
                std::cout
                    << (match ? "AUDIT=COCOK\n" : "AUDIT=BEDA\n");
                return match ? 0 : 1;
            }

            return 0;
        }

        if (
            command == "vault" &&
            argc >= 3 &&
            std::string_view(argv[2]) == "facts"
        ) {
            if (argc != 5 && argc != 6) {
                throw std::runtime_error(
                    "Usage: rb1 vault facts <vault.idx> <facts.txt> [--json]"
                );
            }

            bool vault_json = false;

            if (argc == 6) {
                if (std::string_view(argv[5]) == "--json") {
                    vault_json = true;
                } else {
                    throw std::runtime_error(
                        "Unknown vault option: " +
                        std::string(argv[5])
                    );
                }
            }

            const auto facts = inspect_vault_facts(argv[3], argv[4]);

            std::size_t valid = 0;

            for (const auto& fact : facts) {
                if (fact.status == "OK") {
                    ++valid;
                }
            }

            const std::size_t invalid = facts.size() - valid;

            if (vault_json) {
                std::cout
                    << vault_facts_json(
                        vault_facts_file_name(argv[3], argv[4]),
                        facts
                    )
                    << '\n';
            } else {
                for (const auto& fact : facts) {
                    std::cout
                        << "FACT " << fact.instruction
                        << " | " << fact.numbers
                        << " | " << fact.expected
                        << " RESULT=" << fact.result
                        << " EXPERT=" << fact.expert
                        << " STATUS=" << fact.status << '\n';
                }

                std::cout
                    << "FACTS total=" << facts.size()
                    << " valid=" << valid
                    << " invalid=" << invalid << '\n';
            }

            return invalid == 0 ? 0 : 1;
        }

        if (
            command == "vault" &&
            argc >= 3 &&
            std::string_view(argv[2]) == "compact"
        ) {
            if (argc < 5) {
                throw std::runtime_error(
                    "Usage: rb1 vault compact <vault.idx> <facts.txt> [--json] [--check] [--out PATH]"
                );
            }

            bool vault_json = false;
            bool check_only = false;
            std::string out_path;

            for (int i = 5; i < argc; ++i) {
                const std::string_view flag = argv[i];

                if (flag == "--json") {
                    vault_json = true;
                } else if (flag == "--check") {
                    check_only = true;
                } else if (flag == "--out" && i + 1 < argc) {
                    out_path = argv[++i];

                    if (out_path.empty()) {
                        throw std::runtime_error("Empty out path");
                    }
                } else {
                    throw std::runtime_error(
                        "Unknown vault option: " +
                        std::string(flag)
                    );
                }
            }

            if (check_only && !out_path.empty()) {
                throw std::runtime_error(
                    "Cannot combine --check and --out"
                );
            }

            const VaultCompactResult result =
                compact_vault_facts(
                    argv[3],
                    argv[4],
                    check_only,
                    out_path
                );

            const bool has_out = !out_path.empty();

            if (vault_json) {
                std::ostringstream json;
                json
                    << "{\"file\":\"" << json_escape(result.file)
                    << "\",\"before\":" << result.before
                    << ",\"after\":" << result.after
                    << ",\"removed\":" << result.removed;

                if (has_out) {
                    json
                        << ",\"source\":\""
                        << json_escape(result.source) << "\"";
                }

                if (check_only) {
                    json << ",\"check\":true";
                }

                json << '}';
                std::cout << json.str() << '\n';
            } else if (check_only) {
                std::cout
                    << "CHECK file=" << result.file
                    << " before=" << result.before
                    << " after=" << result.after
                    << " removed=" << result.removed << '\n';
            } else if (has_out) {
                std::cout
                    << "COMPACT file=" << result.file
                    << " source=" << result.source
                    << " before=" << result.before
                    << " after=" << result.after
                    << " removed=" << result.removed << '\n';
            } else {
                std::cout
                    << "COMPACT file=" << result.file
                    << " before=" << result.before
                    << " after=" << result.after
                    << " removed=" << result.removed << '\n';
            }

            return 0;
        }

        if (
            command == "vault" &&
            argc >= 3 &&
            std::string_view(argv[2]) == "record"
        ) {
            const bool batch_mode =
                argc >= 6 &&
                std::string_view(argv[5]) == "--batch";
            const bool from_file_mode =
                argc >= 6 &&
                std::string_view(argv[5]) == "--from-file";

            if (
                batch_mode &&
                argc >= 7 &&
                std::string_view(argv[6]) == "--from-file"
            ) {
                throw std::runtime_error(
                    "Cannot combine --batch with --from-file"
                );
            }

            if (!batch_mode && !from_file_mode && argc != 7 && argc != 8) {
                throw std::runtime_error(
                    "Usage: rb1 vault record <vault.idx> <facts.txt> <instruction> <numbers> [--json]"
                );
            }

            if (batch_mode && argc != 6 && argc != 7) {
                throw std::runtime_error(
                    "Usage: rb1 vault record <vault.idx> <facts.txt> --batch [--json]"
                );
            }

            std::string from_file;

            if (from_file_mode) {
                if (argc < 7) {
                    throw std::runtime_error(
                        "Missing from-file path"
                    );
                }

                from_file = argv[6];

                if (from_file.empty()) {
                    throw std::runtime_error(
                        "Missing from-file path"
                    );
                }

                if (argc > 8) {
                    throw std::runtime_error(
                        "Usage: rb1 vault record <vault.idx> <facts.txt> --from-file <path> [--json]"
                    );
                }
            }

            bool vault_json = false;

            if (from_file_mode && argc == 8) {
                if (std::string_view(argv[7]) == "--json") {
                    vault_json = true;
                } else if (std::string_view(argv[7]) == "--batch") {
                    throw std::runtime_error(
                        "Cannot combine --batch with --from-file"
                    );
                } else {
                    throw std::runtime_error(
                        "Unknown vault option: " +
                        std::string(argv[7])
                    );
                }
            } else if (
                (!batch_mode && !from_file_mode && argc == 8) ||
                (batch_mode && argc == 7)
            ) {
                const int flag_index = batch_mode ? 6 : 7;

                if (std::string_view(argv[flag_index]) == "--json") {
                    vault_json = true;
                } else {
                    throw std::runtime_error(
                        "Unknown vault option: " +
                        std::string(argv[flag_index])
                    );
                }
            }

            std::vector<VaultRecordResult> records;

            if (batch_mode || from_file_mode) {
                std::ifstream from_input;

                if (from_file_mode) {
                    from_input.open(from_file);

                    if (!from_input) {
                        throw std::runtime_error(
                            "Cannot open from-file: " + from_file
                        );
                    }
                }

                std::istream& source =
                    from_file_mode ? from_input : std::cin;
                std::vector<std::pair<std::string, std::string>> queries;
                std::string line;

                while (std::getline(source, line)) {
                    if (!line.empty() && line.back() == '\r') {
                        line.pop_back();
                    }

                    const std::string trimmed = trim(line);

                    if (trimmed.empty() || trimmed[0] == '#') {
                        continue;
                    }

                    const auto separator = trimmed.find('|');

                    if (separator == std::string::npos) {
                        throw std::runtime_error(
                            "Invalid batch line (expected 'instruction | numbers'): " +
                            trimmed
                        );
                    }

                    const std::string instruction =
                        trim(trimmed.substr(0, separator));
                    const std::string numbers =
                        trim(trimmed.substr(separator + 1));

                    if (instruction.empty() || numbers.empty()) {
                        throw std::runtime_error(
                            "Invalid batch line (expected 'instruction | numbers'): " +
                            trimmed
                        );
                    }

                    queries.emplace_back(instruction, numbers);
                }

                records = record_vault_facts(
                    argv[3],
                    argv[4],
                    queries
                );
            } else {
                records.push_back(
                    record_vault_fact(
                        argv[3],
                        argv[4],
                        argv[5],
                        argv[6]
                    )
                );
            }

            for (const auto& record : records) {
                if (vault_json) {
                    std::cout
                        << "{\"instruction\":\""
                        << json_escape(record.instruction)
                        << "\",\"numbers\":\""
                        << json_escape(record.numbers)
                        << "\",\"expert\":\""
                        << json_escape(record.expert)
                        << "\",\"result\":\""
                        << json_escape(record.result)
                        << "\",\"source\":\""
                        << json_escape(record.source)
                        << "\",\"file\":\""
                        << json_escape(record.file)
                        << "\",\"appended\":"
                        << (record.appended ? "true" : "false")
                        << '}' << '\n';
                } else if (batch_mode || from_file_mode) {
                    std::cout
                        << "RECORDED " << record.instruction
                        << " | " << record.numbers
                        << " | " << record.result
                        << " EXPERT=" << record.expert
                        << " SOURCE=" << record.source
                        << " APPENDED="
                        << (record.appended ? 1 : 0) << '\n';
                } else {
                    std::cout
                        << "RECORD_EXPERT=" << record.expert << '\n'
                        << "RECORD_RESULT=" << record.result << '\n'
                        << "RECORD_SOURCE=" << record.source << '\n'
                        << "RECORD_FILE=" << record.file << '\n'
                        << "RECORD_APPENDED="
                        << (record.appended ? 1 : 0) << '\n';
                }
            }

            return 0;
        }

        if (
            command == "vault" &&
            argc >= 3 &&
            std::string_view(argv[2]) == "derive"
        ) {
            if (argc != 8 && argc != 9) {
                throw std::runtime_error(
                    "Usage: rb1 vault derive <vault.idx> <train.txt> <validation.txt> <out.rbn> <EXPERT> [--json]"
                );
            }

            bool vault_json = false;

            if (argc == 9) {
                if (std::string_view(argv[8]) == "--json") {
                    vault_json = true;
                } else {
                    throw std::runtime_error(
                        "Unknown vault option: " +
                        std::string(argv[8])
                    );
                }
            }

            const VaultSummary summary = derive_vault_link(
                argv[3],
                argv[4],
                argv[5],
                argv[6],
                argv[7]
            );
            print_vault_summary(summary, vault_json);
            return 0;
        }

        if (
            command == "vault" &&
            argc >= 3 &&
            std::string_view(argv[2]) == "add"
        ) {
            if (argc != 6 && argc != 7) {
                throw std::runtime_error(
                    "Usage: rb1 vault add <vault.idx> <model> <EXPERT> [--json]"
                );
            }

            bool vault_json = false;

            if (argc == 7) {
                if (std::string_view(argv[6]) == "--json") {
                    vault_json = true;
                } else {
                    throw std::runtime_error(
                        "Unknown vault option: " +
                        std::string(argv[6])
                    );
                }
            }

            const VaultSummary summary =
                add_vault_link(argv[3], argv[4], argv[5]);
            print_vault_summary(summary, vault_json);
            return 0;
        }

        if (command == "vault" && (argc == 3 || argc == 4)) {
            bool vault_json = false;

            if (argc == 4) {
                if (std::string_view(argv[3]) == "--json") {
                    vault_json = true;
                } else {
                    throw std::runtime_error(
                        "Unknown vault option: " +
                        std::string(argv[3])
                    );
                }
            }

            const VaultSummary summary = load_vault(argv[2]);
            print_vault_summary(summary, vault_json);
            return 0;
        }

        if (command == "core" && argc >= 4) {
            const auto expert = expert_id(argv[2]);
            const auto expert_name = EXPERT_NAMES[expert];
            int decimals = 0;
            bool core_json = false;

            for (int i = 4; i < argc; ++i) {
                const std::string_view flag = argv[i];

                if (flag == "--decimals" && i + 1 < argc) {
                    decimals = parse_decimals_value(argv[++i]);
                } else if (flag == "--json") {
                    core_json = true;
                } else {
                    throw std::runtime_error(
                        "Unknown core option: " +
                        std::string(flag)
                    );
                }
            }

            const ParsedInput input =
                parse_input_numbers(argv[3], decimals);
            const std::string result = format_input_result(
                static_cast<Expert>(expert),
                input,
                decimals
            );

            if (core_json) {
                std::cout
                    << "{\"expert\":\"" << expert_name << '"'
                    << ",\"result\":\""
                    << json_escape(result) << '"'
                    << ",\"decimals\":" << decimals
                    << '}' << '\n';
            } else {
                std::cout << result << '\n';
            }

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
