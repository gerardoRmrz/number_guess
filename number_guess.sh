#!/bin/bash

PSQL="psql -X --username=freecodecamp --dbname=number_guess --tuples-only -c"

MAIN_MENU(){
	echo "Enter your username:"
	read USER_NAME
	# search for the user in the database
	USER_ID=$($PSQL "SELECT user_id FROM users WHERE user_name='$USER_NAME'")
	# if no user was found in database
	if [[ -z $USER_ID ]]
	then
		echo -e "Welcome, $USER_NAME! It looks like this is your first time here."
		# insert new user name into database
		INSERT_NEW_USER_RESULT=$($PSQL "INSERT INTO users (user_name) VALUES('$USER_NAME')")
		# get th user id
		USER_ID=$($PSQL "SELECT user_id from users WHERE user_name='$USER_NAME'")
	else
		# get the user id
		USER_NAME_DB=$($PSQL "SELECT user_name from users WHERE user_id='$USER_ID'")
		USER_NAME_FORMATTED=$(echo $USER_NAME_DB | sed 's/ //g')
		# calculating the total played games
		TOTAL_PLAYED_GAMES=$($PSQL "SELECT COUNT(*) FROM games INNER JOIN users USING(user_id) WHERE user_id=$USER_ID")
		TOTAL_PLAYED_GAMES_FORMATTED=$(echo $TOTAL_PLAYED_GAMES | sed 's/ //g')
		# calculating the best game
		BEST_GAME=$($PSQL "SELECT MIN(guesses_to_win) FROM games WHERE user_id=$USER_ID")
		BEST_GAME_FORMATTED=$(echo $BEST_GAME | sed 's/ //g')
		echo "Welcome back, $USER_NAME_FORMATTED! You have played $TOTAL_PLAYED_GAMES_FORMATTED games, and your best game took $BEST_GAME_FORMATTED guesses."
	fi
	echo "Guess the secret number between 1 and 1000:"
	RANDOM_NUMBER=$(RANDOM_GENERATOR)
#	echo $RANDOM_NUMBER
#	GUIVEN_NUMBER=$(CHECK_INPUT)
        read GUIVEN_NUMBER
	while [[ ! $GUIVEN_NUMBER =~ ^[0-9]+$ ]]
	do
		echo "That is not an integer, guess again:"
		read GUIVEN_NUMBER
	done
#	echo -e "\nGUIVEN_NUMBER: $GUIVEN_NUMBER"
	TRIES=1
	while (( $GUIVEN_NUMBER != $RANDOM_NUMBER ))
	do
		if (( $GUIVEN_NUMBER > $RANDOM_NUMBER ))
		then
			echo "It's lower than that, guess again:"
		elif (( $GUIVEN_NUMBER < $RANDOM_NUMBER  ))
		then
			echo "It's higher than that, guess again:"
		fi
		read GUIVEN_NUMBER
		while [[ ! $GUIVEN_NUMBER =~ ^[0-9]+$ ]]
		do
			echo "That is not an integer, guess again:"
			read GUIVEN_NUMBER
		done
		((TRIES++))
	done
	INSERT_NEW_GAME=$($PSQL "INSERT INTO games(user_id, guesses_to_win) VALUES($USER_ID, $TRIES)")
	echo "You guessed it in $TRIES tries. The secret number was $RANDOM_NUMBER. Nice job!"
	}

RANDOM_GENERATOR(){
	N=$(( RANDOM % 1000 ))
	echo "$N"
}

MAIN_MENU
