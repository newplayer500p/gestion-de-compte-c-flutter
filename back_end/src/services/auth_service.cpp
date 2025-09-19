#include "auth_service.hpp"
#include "../utils/password.hpp"
#include <jwt-cpp/jwt.h>
#include <sstream>
#include <ctime>
#include <chrono>
#include <mysqlx/xdevapi.h>
#include <iostream>

AuthService::AuthService(DB &db, const Config &cfg)
    : db_(db), jwt_secret_(cfg.jwt_secret) {}

// signUp
std::pair<std::string, std::string> AuthService::signUp(
    const std::string &name,
    const std::string &email,
    const std::string &numero_cin,
    const std::string &password)
{
    try {
        // chaque requête utilise sa propre session (thread-safe)
        auto sess = db_.create_session();

        std::string pwd_hash = hash_password(password);

        // insertion user
        try {
            mysqlx::SqlStatement stmt = sess->sql(
                "INSERT INTO users(name,email,numero_cin,password_hash) VALUES (?, ?, ?, ?)");
            stmt.bind(name, email, numero_cin, pwd_hash);
            stmt.execute();
        } catch (const mysqlx::Error &e) {
            std::cerr << "[signUp] MySQL error during INSERT users: " << e.what() << std::endl;
            throw;
        }

        // récupérer last insert id
        long long user_id = 0;
        try {
            mysqlx::SqlResult r = sess->sql("SELECT LAST_INSERT_ID()").execute();
            mysqlx::Row row = r.fetchOne();
            if (!row) {
                throw std::runtime_error("Impossible de récupérer l'id utilisateur");
            }
            user_id = row[0].get<long long>();
        } catch (const mysqlx::Error &e) {
            std::cerr << "[signUp] MySQL error when getting LAST_INSERT_ID: " << e.what() << std::endl;
            throw;
        }

        std::string account_number = generate_account_number(user_id);

        // insert account
        try {
            mysqlx::SqlStatement stmt2 = sess->sql(
                "INSERT INTO accounts (user_id, account_number, balance) VALUES (?, ?, 0)");
            stmt2.bind(user_id, account_number);
            stmt2.execute();
        } catch (const mysqlx::Error &e) {
            std::cerr << "[signUp] MySQL error during INSERT accounts: " << e.what() << std::endl;
            throw;
        }

        // créer JWT
        auto token = jwt::create()
                         .set_issuer("mon_app_compte")
                         .set_type("JWS")
                         .set_payload_claim("uid", jwt::claim(std::to_string(user_id)))
                         .set_issued_at(std::chrono::system_clock::now())
                         .sign(jwt::algorithm::hs256{jwt_secret_});

        return {account_number, token};
    } catch (const mysqlx::Error &e) {
        std::cerr << "[signUp] mysqlx::Error caught: " << e.what() << std::endl;
        throw std::runtime_error(std::string("DB error: ") + e.what());
    }
}

// login
std::string AuthService::login(const std::string &account_number, const std::string &password)
{
    try {
        auto sess = db_.create_session();

        mysqlx::SqlStatement stmt = sess->sql(
            "SELECT u.id, u.password_hash FROM accounts a JOIN users u ON a.user_id = u.id WHERE a.account_number = ?");
        stmt.bind(account_number);
        mysqlx::SqlResult res = stmt.execute();
        mysqlx::Row row = res.fetchOne();
        if (!row)
            throw std::runtime_error("Compte introuvable");

        long long user_id = row[0].get<long long>();
        std::string pass_hash = row[1].get<std::string>();

        if (!verify_password(password, pass_hash))
            throw std::runtime_error("Mot de passe incorrect");

        auto token = jwt::create()
                         .set_issuer("mon_app_compte")
                         .set_type("JWS")
                         .set_payload_claim("uid", jwt::claim(std::to_string(user_id)))
                         .set_issued_at(std::chrono::system_clock::now())
                         .sign(jwt::algorithm::hs256{jwt_secret_});

        std::cout << "token: " << token << std::endl;
        return token;
    } catch (const mysqlx::Error &e) {
        std::ostringstream oss;
        oss << "DB error: " << e.what();
        throw std::runtime_error(oss.str());
    }
}

std::string AuthService::generate_account_number(long long user_id) {
    std::ostringstream oss;
    oss << user_id << std::time(nullptr);
    std::string s = oss.str();
    if (s.size() > 12) s = s.substr(s.size() - 12);
    while (s.size() < 12) s = "0" + s;
    return s;
}
