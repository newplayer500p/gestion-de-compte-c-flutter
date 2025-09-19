#pragma once

#include <string>
#include "../repos/db.hpp"

class AuthService {
public:
    AuthService(DB &db, const Config &cfg);

    // signUp retourne <account_number, token>
    std::pair<std::string, std::string> signUp(
        const std::string &name,
        const std::string &email,
        const std::string &numero_cin,
        const std::string &password
    );

    std::string login(const std::string &account_number, const std::string &password);

private:
    DB &db_;
    std::string jwt_secret_;

    std::string generate_account_number(long long user_id);
};
