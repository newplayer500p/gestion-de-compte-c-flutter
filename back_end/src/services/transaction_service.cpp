#include "transaction_service.hpp"
#include "account_service.hpp"
#include <mysqlx/xdevapi.h>
#include <iostream>

TransactionService::TransactionService(DB &db) : db_(db) {}

bool TransactionService::deposit(const std::string &account_number, double amount) {
    std::cout << "[deposit] start for acc=" << account_number << " amount=" << amount << std::endl;
    
    if (amount <= 0) {
        std::cout << "[deposit] invalid amount\n";
        return false;
    }
    
    mysqlx::Session &sess = db_.session();
    
    std::cout << "[deposit] got session\n";

    
    try {

        sess.startTransaction();
        std::cout << "[deposit] transaction started\n";

        AccountService as(db_);
        std::cout << "[deposit] created AccountService\n";

        if (!as.updateBalance(account_number, amount)) {
            std::cerr << "[deposit] updateBalance failed\n";
            sess.rollback();
            return false;
        }

        std::cout << "[deposit] updateBalance OK\n";
        
        sess.sql("INSERT INTO transactions (account_id, type, amount) VALUES ((SELECT id FROM accounts WHERE account_number = ?), 'deposit', ?)")
            .bind(account_number, amount)
            .execute();

        std::cout << "[deposit] insert transaction OK\n";
        
        sess.commit();
        std::cout << "[deposit] commit OK\n";

        return true;
    } catch (const mysqlx::Error &e) {
        std::cerr << "[deposit] mysqlx::Error: " << e.what() << std::endl;
        try { sess.rollback(); } catch(...) {}
        throw;
    } catch (const std::exception &e) {
        std::cerr << "[deposit] std::exception: " << e.what() << std::endl;
        try { sess.rollback(); } catch(...) {}
        throw;
    } catch (...) {
        std::cerr << "[deposit] Unknown error\n";
        try { sess.rollback(); } catch(...) {}
        throw;
    }
}

bool TransactionService::withdraw(const std::string &account_number, double amount) {
    if (amount <= 0) return false;
    
    mysqlx::Session &sess = db_.session();
    sess.startTransaction();
    
    try {
        AccountService as(db_);
        double current_balance = as.getBalance(account_number);
        if (current_balance < amount) {
            sess.rollback();
            return false;
        }
        
        if (!as.updateBalance(account_number, -amount)) {
            sess.rollback();
            return false;
        }
        
        sess.sql("INSERT INTO transactions (account_id, type, amount) VALUES ((SELECT id FROM accounts WHERE account_number = ?), 'withdraw', ?)")
            .bind(account_number, amount)
            .execute();
        
        sess.commit();
        return true;
    } catch (...) {
        sess.rollback();
        throw;
    }
}

bool TransactionService::transfer(const std::string &from_account, const std::string &to_account, double amount) {
    if (amount <= 0) return false;
    
    mysqlx::Session &sess = db_.session();
    sess.startTransaction();
    
    try {
        AccountService as(db_);
        double from_balance = as.getBalance(from_account);
        if (from_balance < amount) {
            sess.rollback();
            return false;
        }
        
        // Récupérer les IDs des comptes
        Account from_acc = as.getAccount(from_account);
        Account to_acc = as.getAccount(to_account);
        
        if (!as.updateBalance(from_account, -amount) || !as.updateBalance(to_account, amount)) {
            sess.rollback();
            return false;
        }
        
        // Modification ici pour utiliser to_account_id
        sess.sql("INSERT INTO transactions (account_id, type, amount, to_account_id) VALUES (?, 'transfer', ?, ?)")
            .bind(from_acc.id, amount, to_acc.id) // Utilisation des IDs
            .execute();
        
        sess.commit();
        return true;
    } catch (...) {
        sess.rollback();
        throw;
    }
}