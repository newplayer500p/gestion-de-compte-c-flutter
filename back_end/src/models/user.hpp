#pragma once
#include <string>

struct User {
  long long id = 0;
  std::string name;
  std::string email;
  std::string numero_cin;
  std::string password_hash;
  
  // Method to delete user (implementation would be in a service, not in the model itself)
  // This is just a declaration to show the method exists
  bool deleteUser();
};