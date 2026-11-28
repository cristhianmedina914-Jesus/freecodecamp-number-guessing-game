-- Fresh practice database only. Existing databases are not overwritten.
CREATE DATABASE number_guess;
\connect number_guess
CREATE TABLE users (
  user_id SERIAL PRIMARY KEY,
  username VARCHAR(22) UNIQUE NOT NULL
);
CREATE TABLE games (
  game_id SERIAL PRIMARY KEY,
  user_id INT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
  guesses INT NOT NULL CHECK (guesses > 0)
);
