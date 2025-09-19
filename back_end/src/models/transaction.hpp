#pragma once
#include <string>
#include <chrono>

struct Transaction {
    long long id = 0;
    long long account_id = 0;
    std::string type;
    double amount = 0.0;
    long long to_account_id = 0; // Changement: string → long long
    std::chrono::system_clock::time_point created_at;
};