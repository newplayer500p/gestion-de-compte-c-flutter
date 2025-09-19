#pragma once

#include <crow.h>
#include <jwt-cpp/jwt.h>
#include <string>
#include <stdexcept>

inline long long verify_token_and_get_uid(const crow::request &req, const std::string &jwt_secret) {
    auto auth_header = req.get_header_value("Authorization");
    if (auth_header.empty()) {
        throw std::runtime_error("Missing token");
    }

    const std::string bearer_prefix = "Bearer ";
    if (auth_header.size() <= bearer_prefix.size() ||
        auth_header.compare(0, bearer_prefix.size(), bearer_prefix) != 0) {
        throw std::runtime_error("Invalid token format");
    }

    std::string token = auth_header.substr(bearer_prefix.size());

    try {
        auto decoded = jwt::decode(token);
        auto verifier = jwt::verify()
            .allow_algorithm(jwt::algorithm::hs256{ jwt_secret })
            .with_issuer("mon_app_compte");

        verifier.verify(decoded);

        if (!decoded.has_payload_claim("uid")) {
            throw std::runtime_error("Token missing uid");
        }
        auto uid_claim = decoded.get_payload_claim("uid");
        auto uid_str = uid_claim.as_string();
        return std::stoll(uid_str);
    } catch (const std::exception &e) {
        throw std::runtime_error(std::string("Invalid token: ") + e.what());
    }
}
