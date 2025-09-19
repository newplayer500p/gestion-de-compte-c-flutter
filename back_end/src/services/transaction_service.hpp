#pragma once
#include "../repos/db.hpp"
#include <string>

class TransactionService {
public:
    TransactionService(DB &db);
    bool deposit(const std::string &account_number, double amount);
    bool withdraw(const std::string &account_number, double amount);
    bool transfer(const std::string &from_account, const std::string &to_account, double amount);
    
private:
    DB &db_;
};