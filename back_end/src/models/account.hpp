#pragma once
#include <string>

struct Account {
  long long id = 0;
  long long user_id = 0;
  std::string account_number;
  double balance = 0.0;
};