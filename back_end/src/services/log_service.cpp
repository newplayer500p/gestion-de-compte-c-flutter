#include "log_service.hpp"
#include <iostream>
#include <stdexcept>

LogService::LogService(DB &db) : db_(db) {}

std::vector<LogService::TransactionLog> LogService::getTransactionsByAccount(mysqlx::Session &sess, const std::string &account_number)
{
    try
    {
        // jointure pour récupérer account_number et to_account_number
        auto stmt = sess.sql(
            "SELECT t.id, t.account_id, a.account_number, t.type, t.amount, t.to_account_id, a2.account_number, "
            "DATE_FORMAT(t.created_at, '%Y-%m-%d %H:%i:%s') AS created_at "
            "FROM `transactions` t "
            "JOIN accounts a ON t.account_id = a.id "
            "LEFT JOIN accounts a2 ON t.to_account_id = a2.id "
            "WHERE a.account_number = ? "
            "ORDER BY t.created_at DESC"
        );

        stmt.bind(account_number);
        auto res = stmt.execute();

        std::vector<TransactionLog> out;
        mysqlx::Row row;
        while ((row = res.fetchOne()))
        {
            TransactionLog t;
            t.id = row[0].get<long long>();
            t.account_id = row[1].get<long long>();
            t.account_number = row[2].get<std::string>();
            t.type = row[3].get<std::string>();
            t.amount = row[4].get<double>();

            // to_account_id may be NULL
            try
            {
                if (!row[5].isNull())
                    t.to_account_id = row[5].get<long long>();
                else
                    t.to_account_id = 0;
            }
            catch (...)
            {
                t.to_account_id = 0;
            }

            try
            {
                if (!row[6].isNull())
                    t.to_account_number = row[6].get<std::string>();
                else
                    t.to_account_number = "";
            }
            catch (...)
            {
                t.to_account_number = "";
            }

            // created_at
            try
            {
                if (!row[7].isNull())
                    t.created_at = row[7].get<std::string>();
                else
                    t.created_at = "";
            }
            catch (...)
            {
                t.created_at = "";
            }

            out.push_back(std::move(t));
        }

        return out;
    }
    catch (const mysqlx::Error &e)
    {
        std::cerr << "[LogService::getTransactionsByAccount] mysqlx::Error: " << e.what() << std::endl;
        throw std::runtime_error(std::string("DB error: ") + e.what());
    }
}

std::vector<LogService::TransactionLog> LogService::getTransactionsByUserId(mysqlx::Session &sess, long long user_id, int limit)
{
    try
    {
        auto stmt = sess.sql(
            "SELECT t.id, t.account_id, a.account_number, t.type, t.amount, t.to_account_id, a2.account_number, "
            "DATE_FORMAT(t.created_at, '%Y-%m-%d %H:%i:%s') AS created_at "
            "FROM `transactions` t "
            "JOIN accounts a ON t.account_id = a.id "
            "LEFT JOIN accounts a2 ON t.to_account_id = a2.id "
            "WHERE a.account_number = ? "
            "ORDER BY t.created_at DESC"
        );
        stmt.bind(user_id, limit);
        auto res = stmt.execute();

        std::vector<TransactionLog> out;
        mysqlx::Row row;
        while ((row = res.fetchOne()))
        {
            TransactionLog t;
            t.id = row[0].get<long long>();
            t.account_id = row[1].get<long long>();
            t.account_number = row[2].get<std::string>();
            t.type = row[3].get<std::string>();
            t.amount = row[4].get<double>();

            try
            {
                if (!row[5].isNull())
                    t.to_account_id = row[5].get<long long>();
                else
                    t.to_account_id = 0;
            }
            catch (...)
            {
                t.to_account_id = 0;
            }

            try
            {
                if (!row[6].isNull())
                    t.to_account_number = row[6].get<std::string>();
                else
                    t.to_account_number = "";
            }
            catch (...)
            {
                t.to_account_number = "";
            }

            try
            {
                if (!row[7].isNull())
                    t.created_at = row[7].get<std::string>();
                else
                    t.created_at = "";
            }
            catch (...)
            {
                t.created_at = "";
            }

            out.push_back(std::move(t));
        }

        return out;
    }
    catch (const mysqlx::Error &e)
    {
        std::cerr << "[LogService::getTransactionsByUserId] mysqlx::Error: " << e.what() << std::endl;
        throw std::runtime_error(std::string("DB error: ") + e.what());
    }
}

std::vector<LogService::TransactionLog> LogService::getRecent(mysqlx::Session &sess, int limit)
{
    try
    {
        auto stmt = sess.sql(
            "SELECT t.id, t.account_id, a.account_number, t.type, t.amount, t.to_account_id, a2.account_number, "
            "DATE_FORMAT(t.created_at, '%Y-%m-%d %H:%i:%s') AS created_at "
            "FROM `transactions` t "
            "JOIN accounts a ON t.account_id = a.id "
            "LEFT JOIN accounts a2 ON t.to_account_id = a2.id "
            "WHERE a.account_number = ? "
            "ORDER BY t.created_at DESC"
        );

        stmt.bind(limit);
        auto res = stmt.execute();

        std::vector<TransactionLog> out;
        mysqlx::Row row;
        while ((row = res.fetchOne()))
        {
            TransactionLog t;
            t.id = row[0].get<long long>();
            t.account_id = row[1].isNull() ? 0 : row[1].get<long long>();
            t.account_number = row[2].isNull() ? "" : row[2].get<std::string>();
            t.type = row[3].isNull() ? "" : row[3].get<std::string>();
            t.amount = row[4].isNull() ? 0.0 : row[4].get<double>();

            try
            {
                if (!row[5].isNull())
                    t.to_account_id = row[5].get<long long>();
                else
                    t.to_account_id = 0;
            }
            catch (...)
            {
                t.to_account_id = 0;
            }

            try
            {
                if (!row[6].isNull())
                    t.to_account_number = row[6].get<std::string>();
                else
                    t.to_account_number = "";
            }
            catch (...)
            {
                t.to_account_number = "";
            }

            try
            {
                if (!row[7].isNull())
                    t.created_at = row[7].get<std::string>();
                else
                    t.created_at = "";
            }
            catch (...)
            {
                t.created_at = "";
            }

            out.push_back(std::move(t));
        }

        return out;
    }
    catch (const mysqlx::Error &e)
    {
        std::cerr << "[LogService::getRecent] mysqlx::Error: " << e.what() << std::endl;
        throw std::runtime_error(std::string("DB error: ") + e.what());
    }
}

// --- versions "confort" qui créent une session locale ---

std::vector<LogService::TransactionLog> LogService::getTransactionsByAccount(const std::string &account_number)
{
    auto sess_ptr = db_.create_session();
    mysqlx::Session &sess = *sess_ptr;
    return getTransactionsByAccount(sess, account_number);
}

std::vector<LogService::TransactionLog> LogService::getTransactionsByUserId(long long user_id, int limit)
{
    auto sess_ptr = db_.create_session();
    mysqlx::Session &sess = *sess_ptr;
    return getTransactionsByUserId(sess, user_id, limit);
}

std::vector<LogService::TransactionLog> LogService::getRecent(int limit)
{
    auto sess_ptr = db_.create_session();
    mysqlx::Session &sess = *sess_ptr;
    return getRecent(sess, limit);
}
