#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read USERNAME

SAVED_USERNAME=${USERNAME//\'/\'\'}

USER_INFO=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$SAVED_USERNAME'")

if [[ -z $USER_INFO ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  $PSQL "INSERT INTO users(username) VALUES('$SAVED_USERNAME')" > /dev/null
else
  IFS="|" read GAMES_PLAYED BEST_GAME <<< "$USER_INFO"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

SECRET_NUM=$(( RANDOM % 1000 + 1 ))
GUESSES=0

echo "Guess the secret number between 1 and 1000:"
while true
do
  read GUESS

  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    continue
  fi

  (( GUESSES++ ))

  if (( GUESS > SECRET_NUM ))
  then
    echo "It's lower than that, guess again:"
  elif (( GUESS < SECRET_NUM ))
  then
    echo "It's higher than that, guess again:"
  else
    $PSQL "UPDATE users SET games_played = games_played + 1, best_game = LEAST(COALESCE(best_game, $GUESSES), $GUESSES) WHERE username='$SAVED_USERNAME'" > /dev/null
    echo "You guessed it in $GUESSES tries. The secret number was $SECRET_NUM. Nice job!"
    break
  fi
done