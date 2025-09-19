#include "middleware.hpp"
#include "routes.hpp"
#include "services/account_service.hpp"
#include "services/transaction_service.hpp"
#include "services/auth_service.hpp"
#include "utils/auth_utils.hpp"
#include <memory>

template <typename Middleware>
void register_routes(crow::App<Middleware> &app, DB &db, const Config &cfg)
{
    auto auth = std::make_shared<AuthService>(db, cfg);
    auto accountService = std::make_shared<AccountService>(db);
    auto transactionService = std::make_shared<TransactionService>(db);

    const std::string jwt_secret = cfg.jwt_secret;

    CROW_ROUTE(app, "/signUp").methods("POST"_method)([auth](const crow::request &req)
                                                      {
        std::string name, email, numero_cin, password;

        try {
            auto x = crow::json::load(req.body);
            if (!x) return crow::response(400, "Invalid JSON");

            name = x["name"].s();
            email = x["email"].s();
            numero_cin = x["numero_cin"].s();
            password = x["password"].s();
        } catch (const std::exception &e) {
            std::cerr << "[/signUp route] exception: " << e.what() << std::endl;
            crow::json::wvalue res; res["error"] = e.what();
            return crow::response(500, res);
        }

        try {
            auto [account_number, token] = auth->signUp(name, email, numero_cin, password);
            crow::json::wvalue res;
            res["account_number"] = account_number;
            res["token"] = token;
            return crow::response{res};
        } catch (const std::exception &e) {
            crow::json::wvalue res; res["error"] = e.what();
            return crow::response(500, res);
        } catch (...) {
            crow::json::wvalue res; res["error"] = "Unknown error occurred";
            return crow::response(500, res);
        } });

    CROW_ROUTE(app, "/login").methods("POST"_method)([auth](const crow::request &req)
                                                     {
        auto x = crow::json::load(req.body);
        if (!x) return crow::response(400, "Invalid JSON");

        std::string account_number = x["account_number"].s();
        std::string password = x["password"].s();

        try {
            std::string token = auth->login(account_number,password);
            crow::json::wvalue res; res["token"] = token;
            return crow::response{res};
        } catch (const std::exception &e) {
            crow::json::wvalue res; res["error"] = e.what();
            return crow::response(500, res);
        } });

    CROW_ROUTE(app, "/account/details").methods("GET"_method)([accountService, jwt_secret](const crow::request &req)
                                                              {
    long long uid;
    try {
        uid = verify_token_and_get_uid(req, jwt_secret);
    } catch (const std::exception &e) {
        crow::json::wvalue res; res["error"] = e.what();
        return crow::response(401, res);
    }

    auto acc_param = req.url_params.get("account_number");
    if (!acc_param) {
        return crow::response(400, "Missing account_number");
    }
    std::string account_number = acc_param;

    try {
        if (!accountService->isAccountOwnedByUser(account_number, uid)) {
            return crow::response(403, "Forbidden");
        }

        // Récupère l'objet Account complet
        Account account = accountService->getAccount(account_number);

        crow::json::wvalue res;
        res["account_number"] = account.account_number;
        res["balance"] = account.balance;
        res["email"] = account.email.empty() ? "" : account.email;
        res["numero_cin"] = account.numero_cin.empty() ? "" : account.numero_cin;
        res["address"] = account.address.empty() ? "" : account.address;

        // Tu peux ajouter id, user_id etc. si utile
        res["id"] = account.id;
        res["user_id"] = account.user_id;

        return crow::response{res};
    } catch (const std::exception& e) {
        crow::json::wvalue res; res["error"] = e.what();
        return crow::response(404, res);
    } });

    CROW_ROUTE(app, "/transaction/deposit").methods("POST"_method)([transactionService, accountService, jwt_secret](const crow::request &req)
                                                                   {
        auto x = crow::json::load(req.body);
        if (!x) return crow::response(400, "Invalid JSON");

        std::string account_number = x["account_number"].s();
        double amount = x["amount"].d();

        long long uid;
        try {
            uid = verify_token_and_get_uid(req, jwt_secret);
        } catch (const std::exception &e) {
            crow::json::wvalue res; res["error"] = e.what();
            return crow::response(401, res);
        }

        if (!accountService->isAccountOwnedByUser(account_number, uid)) {
            return crow::response(403, "Forbidden");
        }

        if (transactionService->deposit(account_number, amount)) {
            return crow::response(200, "Deposit successful");
        } else {
            return crow::response(400, "Deposit failed");
        } });

    CROW_ROUTE(app, "/transaction/withdraw").methods("POST"_method)([transactionService, accountService, jwt_secret](const crow::request &req)
                                                                    {
        auto x = crow::json::load(req.body);
        if (!x) return crow::response(400, "Invalid JSON");

        std::string account_number = x["account_number"].s();
        double amount = x["amount"].d();

        long long uid;
        try {
            uid = verify_token_and_get_uid(req, jwt_secret);
        } catch (const std::exception &e) {
            crow::json::wvalue res; res["error"] = e.what();
            return crow::response(401, res);
        }

        if (!accountService->isAccountOwnedByUser(account_number, uid)) {
            return crow::response(403, "Forbidden");
        }

        if (transactionService->withdraw(account_number, amount)) {
            return crow::response(200, "Withdrawal successful");
        } else {
            return crow::response(400, "Withdrawal failed");
        } });

    CROW_ROUTE(app, "/transaction/transfer").methods("POST"_method)([transactionService, accountService, jwt_secret](const crow::request &req)
                                                                    {
        auto x = crow::json::load(req.body);
        if (!x) return crow::response(400, "Invalid JSON");

        std::string from_account = x["from_account"].s();
        std::string to_account = x["to_account"].s();
        double amount = x["amount"].d();

        long long uid;
        try {
            uid = verify_token_and_get_uid(req, jwt_secret);
        } catch (const std::exception &e) {
            crow::json::wvalue res; res["error"] = e.what();
            return crow::response(401, res);
        }

        if (!accountService->isAccountOwnedByUser(from_account, uid)) {
            return crow::response(403, "Forbidden");
        }

        if (transactionService->transfer(from_account, to_account, amount)) {
            return crow::response(200, "Transfer successful");
        } else {
            return crow::response(400, "Transfer failed");
        } });
}

template void register_routes<SimpleCORS>(crow::App<SimpleCORS> &, DB &, const Config &);
