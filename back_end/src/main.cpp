#include "app/run_server.hpp"
#include <iostream>
#include <exception>

void global_exception_handler() {
    try {
        std::rethrow_exception(std::current_exception());
    } catch (const std::exception& e) {
        std::cerr << "Uncaught exception: " << e.what() << std::endl;
    } catch (...) {
        std::cerr << "Unknown exception occurred" << std::endl;
    }
    std::abort();
}

int main()
{
    std::set_terminate(global_exception_handler);
    
    auto cfg = Config::load();
    std::cout << "Starting server on port " << cfg.server_port << std::endl;
    try
    {
        run_server(cfg);
    }
    catch (const std::exception &e)
    {
        std::cerr << "Fatal error: " << e.what() << std::endl;
        return 1;
    }
    return 0;
}