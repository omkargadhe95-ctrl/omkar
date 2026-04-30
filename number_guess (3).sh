#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

echo "Enter your username:"
read USERNAME

# Get user data
USER_DATA=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_DATA ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  INSERT_USER=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
else
  echo "$USER_DATA" | while IFS="|" read GAMES_PLAYED BEST_GAME
  do
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  done
fi

echo "Guess the secret number between 1 and 1000:"
GUESS_COUNT=0

while true
do
  read USER_GUESS
  ((GUESS_COUNT++))

  if [[ ! $USER_GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  elif [[ $USER_GUESS -eq $SECRET_NUMBER ]]
  then
    echo "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"
    break
  elif [[ $USER_GUESS -gt $SECRET_NUMBER ]]
  then
    echo "It's lower than that, guess again:"
  else
    echo "It's higher than that, guess again:"
  fi
done

# Update database
G_PLAYED=$($PSQL "SELECT games_played FROM users WHERE username='$USERNAME'")
B_GAME=$($PSQL "SELECT best_game FROM users WHERE username='$USERNAME'")

NEW_G_PLAYED=$(( G_PLAYED + 1 ))

if [[ $B_GAME -eq 0 || $GUESS_COUNT -lt $B_GAME ]]
then
  UPDATE_STATS=$($PSQL "UPDATE users SET games_played=$NEW_G_PLAYED, best_game=$GUESS_COUNT WHERE username='$USERNAME'")
else
  UPDATE_STATS=$($PSQL "UPDATE users SET games_played=$NEW_G_PLAYED WHERE username='$USERNAME'")
fi