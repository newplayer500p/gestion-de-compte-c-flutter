#include "account_service.hpp"
#include <mysqlx/xdevapi.h>
#include <iostream>
#include <stdexcept>

AccountService::AccountService(DB &db) : db_(db) { }

// --- versions qui prennent une session (utiles pour transaction multi-opérations) ---
Account AccountService::getAccount(mysqlx::Session &sess, const std::string &account_number) {
    std::cout << "[AccountService::getAccount(session)] account=" << account_number << std::endl;
    try {
        // sélectionner depuis accounts + users (LEFT JOIN pour éviter fail si user absent — normalement impossible)
        auto result = sess.sql(
            "SELECT a.id, a.user_id, a.account_number, a.balance, u.name, u.email, u.numero_cin "
            "FROM accounts a "
            "LEFT JOIN users u ON a.user_id = u.id "
            "WHERE a.account_number = ?")
            .bind(account_number)
            .execute();

        auto row = result.fetchOne();
        if (!row) throw std::runtime_error("Account not found");

        Account account;
        account.id = row[0].get<long long>();
        account.user_id = row[1].get<long long>();
        account.account_number = row[2].get<std::string>();
        account.balance = row[3].get<double>();

        // email (index 4) et numero_cin (index 5) — vérifier NULL
        try {
            if (!row[4].isNull()) account.name = row[4].get<std::string>();
        } catch (...) { /* ignore if absent/NULL */ }

        try {
            if (!row[5].isNull()) account.email = row[5].get<std::string>();
        } catch (...) { /* ignore if absent/NULL */ }

        try {
            if (!row[6].isNull()) account.numero_cin = row[6].get<std::string>();
        } catch (...) { }

        // si tu as address dans users, ajoute la colonne SELECT et la récupération ici

        return account;
    } catch (const mysqlx::Error &e) {
        std::cerr << "[AccountService::getAccount(session)] mysqlx::Error: " << e.what() << std::endl;
        throw std::runtime_error(std::string("DB error: ") + e.what());
    }
}



bool AccountService::updateBalance(mysqlx::Session &sess, const std::string &account_number, double amount) {
    std::cout << "[AccountService::updateBalance(session)] acc=" << account_number << " amount=" << amount << std::endl;
    try {
        auto result = sess.sql("UPDATE accounts SET balance = balance + ? WHERE account_number = ?")
            .bind(amount, account_number)
            .execute();

        auto affected = result.getAffectedItemsCount();
        std::cout << "[AccountService::updateBalance(session)] affected=" << affected << std::endl;
        return affected > 0;
    } catch (const mysqlx::Error &e) {
        std::cerr << "[AccountService::updateBalance(session)] mysqlx::Error: " << e.what() << std::endl;
        throw std::runtime_error(std::string("DB error: ") + e.what());
    }
}

// --- versions "confort" qui créent une session locale (safe pour multithread) ---
Account AccountService::getAccount(const std::string &account_number) {
    // crée une session locale à partir du DB (chaque appel a sa propre connexion)
    auto sess_ptr = db_.create_session();
    mysqlx::Session &sess = *sess_ptr;
    return getAccount(sess, account_number);
}

double AccountService::getBalance(const std::string &account_number) {
    Account a = getAccount(account_number);
    return a.balance;
}

bool AccountService::updateBalance(const std::string &account_number, double amount) {
    auto sess_ptr = db_.create_session();
    mysqlx::Session &sess = *sess_ptr;
    return updateBalance(sess, account_number, amount);
}

bool AccountService::isAccountOwnedByUser(const std::string &account_number, long long user_id) {
    auto sess = db_.create_session();
    mysqlx::SqlStatement stmt = sess->sql("SELECT user_id FROM accounts WHERE account_number = ?");
    stmt.bind(account_number);
    mysqlx::SqlResult res = stmt.execute();
    mysqlx::Row row = res.fetchOne();
    if (!row) return false;
    long long db_user_id = row[0].get<long long>();
    return db_user_id == user_id;
}
