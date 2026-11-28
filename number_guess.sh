#!/bin/bash
PSQL="psql -X --username=freecodecamp --dbname=number_guess --no-align --tuples-only -q -v ON_ERROR_STOP=1 -c"

printf 'Enter your username:
'
read -r USERNAME || exit 1
SQL_USERNAME=$(printf '%s' "$USERNAME" | sed "s/'/''/g")
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$SQL_USERNAME';") || exit 1
if [[ -z $USER_ID ]]; then
  USER_ID=$($PSQL "WITH inserted AS (INSERT INTO users(username) VALUES ('$SQL_USERNAME') RETURNING user_id) SELECT user_id FROM inserted;") || exit 1
  printf 'Welcome, %s! It looks like this is your first time here.
' "$USERNAME"
else
  STATS=$($PSQL "SELECT COUNT(*), COALESCE(MIN(guesses), 0) FROM games WHERE user_id=$USER_ID;") || exit 1
  IFS='|' read -r GAMES_PLAYED BEST_GAME <<< "$STATS"
  printf 'Welcome back, %s! You have played %s games, and your best game took %s guesses.
' "$USERNAME" "$GAMES_PLAYED" "$BEST_GAME"
fi

SECRET_NUMBER=$((RANDOM % 1000 + 1))
NUMBER_OF_GUESSES=0
printf 'Guess the secret number between 1 and 1000:
'
while read -r GUESS; do
  ((NUMBER_OF_GUESSES += 1))
  if [[ ! $GUESS =~ ^[+-]?[0-9]+$ ]]; then
    printf 'That is not an integer, guess again:
'
    continue
  fi
  DIGITS=$GUESS
  DIGITS=${DIGITS#-}
  DIGITS=${DIGITS#+}
  while [[ ${#DIGITS} -gt 1 && $DIGITS == 0* ]]; do
    DIGITS=${DIGITS#0}
  done
  if [[ $GUESS == -* || $DIGITS == 0 ]]; then
    printf "It's higher than that, guess again:
"
  elif [[ $DIGITS =~ ^[0-9]{5,}$ ]]; then
    printf "It's lower than that, guess again:
"
  else
    VALUE=$((10#$DIGITS))
    if ((VALUE > SECRET_NUMBER)); then
      printf "It's lower than that, guess again:
"
    elif ((VALUE < SECRET_NUMBER)); then
      printf "It's higher than that, guess again:
"
    else
      $PSQL "INSERT INTO games(user_id, guesses) VALUES ($USER_ID, $NUMBER_OF_GUESSES);" >/dev/null || exit 1
      printf 'You guessed it in %s tries. The secret number was %s. Nice job!
' "$NUMBER_OF_GUESSES" "$SECRET_NUMBER"
      exit 0
    fi
  fi
done
exit 1
