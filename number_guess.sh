#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -h 127.0.0.1 -t --no-align -c"

SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

# Get username
echo "Enter your username:"
read USERNAME

# Look up user
USER_ROW=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_ROW ]]; then
  # New user
  $PSQL "INSERT INTO users(username) VALUES('$USERNAME')" > /dev/null
  echo "Welcome, $USERNAME! It looks like this is your first time here."
else
  GAMES_PLAYED=$(echo $USER_ROW | cut -d'|' -f1)
  BEST_GAME=$(echo $USER_ROW | cut -d'|' -f2)
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Guessing loop
echo "Guess the secret number between 1 and 1000:"
GUESSES=0

while true; do
  read GUESS

  # Validate integer (positive integers only)
  if ! [[ $GUESS =~ ^[0-9]+$ ]]; then
    echo "That is not an integer, guess again:"
    continue
  fi

  (( GUESSES++ ))

  if [[ $GUESS -lt $SECRET_NUMBER ]]; then
    echo "It's higher than that, guess again:"
  elif [[ $GUESS -gt $SECRET_NUMBER ]]; then
    echo "It's lower than that, guess again:"
  else
    echo "You guessed it in $GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"

    # Update stats
    CURRENT=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME'")
    CURRENT_GAMES=$(echo $CURRENT | cut -d'|' -f1)
    CURRENT_BEST=$(echo $CURRENT | cut -d'|' -f2)
    NEW_GAMES=$(( CURRENT_GAMES + 1 ))

    if [[ -z $CURRENT_BEST ]] || [[ $GUESSES -lt $CURRENT_BEST ]]; then
      $PSQL "UPDATE users SET games_played=$NEW_GAMES, best_game=$GUESSES WHERE username='$USERNAME'" > /dev/null
    else
      $PSQL "UPDATE users SET games_played=$NEW_GAMES WHERE username='$USERNAME'" > /dev/null
    fi

    break
  fi
done
