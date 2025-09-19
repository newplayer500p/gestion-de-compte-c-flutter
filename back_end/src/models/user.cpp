#pragma once
#include <string>

struct User {
  long long id = 0;
  std::string name;
  std::string email;
  std::string numero_cin;
  std::string password_hash;
};
