#! /bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read USERNAME

SAVED_USERNAME=${USERNAME//\'/\'\'}

USER_INFO=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$SAFE_USERNAEM'")

if [[ -z $USER_INFO ]]
then
  echo "Welcome, $USERNAME! It looks to be your first time"
  $PSQL "INSERT INTO users(username) VALUES('$SAFE_USERNAME')">/dev/null
else
  IFS="|" read GAMES_PLAYED BEST_GAME <<< "$USER_INFO"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi