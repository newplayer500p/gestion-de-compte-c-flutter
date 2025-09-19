#pragma once
#include <mysqlx/xdevapi.h>   // <- inclure la vraie définition
#include "../repos/db.hpp"
#include "../models/account.hpp"
#include <string>

class AccountService {
public:
    explicit AccountService(DB &db);

    // API thread-safe : utiliser une session fournie (préférée pour transactions)
    Account getAccount(mysqlx::Session &sess, const std::string &account_number);
    bool updateBalance(mysqlx::Session &sess, const std::string &account_number, double amount);

    // API pratique : crée sa propre session (sécurisé multi-thread)
    Account getAccount(const std::string &account_number);
    double getBalance(const std::string &account_number);
    bool updateBalance(const std::string &account_number, double amount);
    bool isAccountOwnedByUser(const std::string &account_number, long long user_id);

private:
    DB &db_;
};
