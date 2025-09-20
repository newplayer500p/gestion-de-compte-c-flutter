// include guards or #pragma once
#pragma once

#include <vector>
#include <string>
#include <memory>
#include <mysqlx/xdevapi.h>
#include "../repos/db.hpp" // adapte selon ton projet : l'en-tête qui expose DB & create_session

class LogService {
public:
    struct TransactionLog {
        long long id;
        long long account_id;
        std::string account_number;
        std::string type;
        double amount;
        // to account (nullable)
        long long to_account_id;
        std::string to_account_number; // empty if null
        std::string created_at; // formatted string tel que retourné par MySQL
    };

    explicit LogService(DB &db);
    // versions avec session (utile pour transactions si besoin)
    std::vector<TransactionLog> getTransactionsByAccount(mysqlx::Session &sess, const std::string &account_number);
    std::vector<TransactionLog> getTransactionsByUserId(mysqlx::Session &sess, long long user_id, int limit = 100);
    std::vector<TransactionLog> getRecent(mysqlx::Session &sess, int limit = 100);

    // versions "confort" qui créent une session locale
    std::vector<TransactionLog> getTransactionsByAccount(const std::string &account_number);
    std::vector<TransactionLog> getTransactionsByUserId(long long user_id, int limit = 100);
    std::vector<TransactionLog> getRecent(int limit = 100);

private:
    DB &db_;
};
