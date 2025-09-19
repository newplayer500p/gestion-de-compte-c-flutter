#pragma once
#include <string>
#include <vector>
#include <random>
#include <stdexcept>
#include <sstream>
#include <iomanip>
extern "C" {
#include <argon2.h>
}

// Helper : convert bytes to hex string
inline std::string to_hex(const std::vector<unsigned char>& data){
  std::ostringstream oss;
  for (auto b : data) oss << std::hex << std::setw(2) << std::setfill('0') << (int)b;
  return oss.str();
}

inline std::vector<unsigned char> from_hex(const std::string &hex){
  std::vector<unsigned char> out;
  out.reserve(hex.size()/2);
  for (size_t i=0;i<hex.size(); i+=2){
    unsigned int byte;
    std::sscanf(hex.substr(i,2).c_str(), "%02x", &byte);
    out.push_back(static_cast<unsigned char>(byte));
  }
  return out;
}

inline std::string hash_password(const std::string &password){
  // Création salt aléatoire 16 bytes
  std::random_device rd; std::mt19937 gen(rd());
  std::uniform_int_distribution<> dis(0,255);
  std::vector<unsigned char> salt(16);
  for (auto &b: salt) b = static_cast<unsigned char>(dis(gen));

  // Paramètres Argon2id
  uint32_t t = 2;          // iterations
  uint32_t m = 1 << 16;    // memory (64 MB)
  uint32_t p = 1;          // parallelism

  size_t hash_len = 32;
  std::vector<unsigned char> hash(hash_len);

  int rc = argon2id_hash_raw(t, m, p,
                             password.data(), password.size(),
                             salt.data(), salt.size(),
                             hash.data(), hash.size());
  if (rc != ARGON2_OK) throw std::runtime_error("Argon2 hashing failed");

  // Retour : salthex$hashhex
  return to_hex(salt) + "$" + to_hex(hash);
}

inline bool verify_password(const std::string &password, const std::string &stored){
  auto pos = stored.find('$');
  if (pos==std::string::npos) return false;
  std::string salthex = stored.substr(0,pos);
  std::string hashhex = stored.substr(pos+1);
  auto salt = from_hex(salthex);
  size_t hash_len = hashhex.size()/2;
  std::vector<unsigned char> hash(hash_len);

  int rc = argon2id_hash_raw(2, 1<<16, 1,
                             password.data(), password.size(),
                             salt.data(), salt.size(),
                             hash.data(), hash.size());
  if (rc != ARGON2_OK) return false;
  return to_hex(hash) == hashhex;
}
