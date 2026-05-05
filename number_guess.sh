#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess_game -t --no-align -c"

GENERATE_RAND_NUM(){
  # generate random number between 1-1000
  RANDOM_NUMBER=$RANDOM
  ((RANDOM_NUMBER %= 1000))
  ((RANDOM_NUMBER += 1))

  START
}

START(){
  echo Enter your username:
  read USERNAME

  # check if username is in the database
  USER_INFO=$($PSQL "SELECT * FROM users WHERE username='$USERNAME'")
  # if not add to database
  if [[ -z $USER_INFO ]]
  then
    INSERT_RESULT=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
    echo "Welcome, $USERNAME! It looks like this is your first time here."
    GAMES_PLAYED=0
    BEST_GAME=1000
  # else display information
  else 
    IFS='|'
    read USER_ID USERNAME GAMES_PLAYED BEST_GAME <<<$USER_INFO
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  fi
  NUMBER_GUESSER
}

NUMBER_GUESSER(){
  GUESS_COUNTER=0
  echo "Guess the secret number between 1 and 1000:"

  # compare guess and random number
  while [[ $GUESS -ne $RANDOM_NUMBER ]]
  do
    read GUESS
    (( GUESS_COUNTER += 1 ))
    
    # check if guess is a number
    if [[ ! $GUESS =~ ^[0-9]+$ ]]
      then
        echo That is not an integer, guess again:

      #if guess is not a number
      else
        # if guess is too high
        if [[ $GUESS -gt $RANDOM_NUMBER ]]
        then
          echo "It's lower than that, guess again:"
        # if guess is too low
        elif [[ $GUESS -lt $RANDOM_NUMBER ]]
        then
          echo "It's higher than that, guess again:"
        elif [[ $GUESS -eq $RANDOM_NUMBER ]]
        # if guess is correct
        then
          echo "You guessed it in $GUESS_COUNTER tries. The secret number was $RANDOM_NUMBER. Nice job!"
          UPDATE_USER_INFO
          break
        fi
    fi
  done
}

UPDATE_USER_INFO(){
  (( GAMES_PLAYED += 1 ))
  if [[ $GUESS_COUNTER -lt $BEST_GAME ]]
  then
    BEST_GAME_UPDATE=$GUESS_COUNTER
  fi
  INSERT_RESULT=$($PSQL "UPDATE users SET games_played=$GAMES_PLAYED, best_game=$BEST_GAME_UPDATE WHERE username='$USERNAME'")
}

GENERATE_RAND_NUM