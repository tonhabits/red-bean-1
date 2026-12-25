// Microbenchmark: skor router RB1 dengan loop bobot vs bitmask + popcount.
// Pemakaian: popcount_bench <model.rbn> [iters]
#include <array>
#include <bit>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <sstream>
#include <string>
#include <unordered_map>
#include <vector>

int main(int argc, char** argv) {
    if (argc < 2) {
        std::printf("usage: popcount_bench <model.rbn> [iters]\n");
        return 2;
    }
    std::ifstream in(argv[1]);
    if (!in) {
        std::printf("cannot open model\n");
        return 1;
    }
    const std::array<std::string, 6> experts = {"SUM", "MIN", "MAX", "COUNT", "RANGE", "SQUARE_SUM"};
    std::string line;
    std::getline(in, line);
    std::vector<std::string> tokens;
    std::vector<std::array<int8_t, 6>> rows;
    std::unordered_map<std::string, int> index;
    while (std::getline(in, line)) {
        if (line == "END_RB1" || line.empty()) continue;
        std::istringstream ss(line);
        std::string tok, exp;
        int w = 0;
        ss >> tok >> exp >> w;
        auto it = index.find(tok);
        if (it == index.end()) {
            index[tok] = static_cast<int>(tokens.size());
            tokens.push_back(tok);
            rows.push_back({});
            it = index.find(tok);
        }
        int e = 0;
        for (int i = 0; i < 6; ++i) {
            if (experts[i] == exp) e = i;
        }
        rows[it->second][e] = static_cast<int8_t>(w);
    }
    const int n = static_cast<int>(tokens.size());
    std::array<uint16_t, 6> pos{};
    std::array<uint16_t, 6> neg{};
    for (int i = 0; i < n; ++i) {
        for (int e = 0; e < 6; ++e) {
            if (rows[i][e] > 0) pos[e] |= static_cast<uint16_t>(1u << i);
            if (rows[i][e] < 0) neg[e] |= static_cast<uint16_t>(1u << i);
        }
    }
    uint16_t mask = 0;
    for (const char* q : {"jumlahkan", "add"}) {
        auto it = index.find(q);
        if (it != index.end()) mask |= static_cast<uint16_t>(1u << it->second);
    }
    const long long iters = argc > 2 ? std::atoll(argv[2]) : 20000000LL;

    std::array<int, 6> score_loop{};
    std::array<int, 6> score_pop{};
    for (int i = 0; i < n; ++i) {
        if (mask & (1u << i)) {
            for (int e = 0; e < 6; ++e) score_loop[e] += rows[i][e];
        }
    }
    for (int e = 0; e < 6; ++e) {
        score_pop[e] = std::popcount(static_cast<unsigned>(mask & pos[e])) -
                       std::popcount(static_cast<unsigned>(mask & neg[e]));
    }
    if (score_loop != score_pop) {
        std::printf("MISMATCH\n");
        return 1;
    }

    volatile int sink = 0;
    const auto t0 = std::chrono::steady_clock::now();
    for (long long it = 0; it < iters; ++it) {
        std::array<int, 6> s{};
        for (int i = 0; i < n; ++i) {
            if (mask & (1u << i)) {
                for (int e = 0; e < 6; ++e) s[e] += rows[i][e];
            }
        }
        sink += s[0];
    }
    const auto t1 = std::chrono::steady_clock::now();
    for (long long it = 0; it < iters; ++it) {
        std::array<int, 6> s{};
        for (int e = 0; e < 6; ++e) {
            s[e] = std::popcount(static_cast<unsigned>(mask & pos[e])) -
                   std::popcount(static_cast<unsigned>(mask & neg[e]));
        }
        sink += s[0];
    }
    const auto t2 = std::chrono::steady_clock::now();

    const double ns_loop = std::chrono::duration<double, std::nano>(t1 - t0).count() / static_cast<double>(iters);
    const double ns_pop = std::chrono::duration<double, std::nano>(t2 - t1).count() / static_cast<double>(iters);
    std::printf("tokens=%d mask=0x%04x iters=%lld\n", n, static_cast<unsigned>(mask), iters);
    std::printf("loop: %.2f ns/query\n", ns_loop);
    std::printf("popcount: %.2f ns/query\n", ns_pop);
    std::printf("speedup: %.2fx\n", ns_loop / ns_pop);
    return 0;
}
