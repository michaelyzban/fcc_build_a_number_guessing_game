#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
RANDOM_NUMBER=$((RANDOM * 1000 / 32768 + 1))

# Number Guessing Game
# Users to guess a number between 1 - 1000

# $RANDOM outputs a pseudo-random integer between 0 and 32767
# This scales $RANDOM across 0..32767 into 1..1000 using integer arithmetic

echo -e "Enter your username:"
read USERNAME

if [[ ! $USERNAME =~ ^[a-zA-Z0-9_-]{1,22}$ ]]
then
  echo -e "\nInvalid username. Use 1 to 22 letters, numbers, underscores, or hyphens."
  exit 1
fi

ESCAPED_USERNAME=${USERNAME//\'/\'\'}

# check user_id exists
USER_ID_CHECK=$($PSQL "SELECT user_id FROM users WHERE username='$ESCAPED_USERNAME'")

if [[ -z $USER_ID_CHECK ]]
then
	# if username doesn't exist
	echo "Welcome, $USERNAME! It looks like this is your first time here."
	
		# insert username and 1 for no_of_games into users
		INSERT_USER=$($PSQL "INSERT INTO users (username, no_of_games) VALUES ('$ESCAPED_USERNAME', 0) ")
		NO_OF_GAMES=0
		LOWEST_GUESSES=""
	# if username exists
	else
	DB_USERNAME=$($PSQL "SELECT username FROM users WHERE username ='$ESCAPED_USERNAME'")
	NO_OF_GAMES=$($PSQL "SELECT no_of_games FROM users WHERE username='$ESCAPED_USERNAME'")
	LOWEST_GUESSES=$($PSQL "SELECT lowest_guesses FROM users WHERE username='$ESCAPED_USERNAME'")

	echo "Welcome back, $DB_USERNAME! You have played $NO_OF_GAMES games, and your best game took $LOWEST_GUESSES guesses."
fi 

echo -e "Guess the secret number between 1 and 1000:"
TRIES=0

while true
do
	read GUESS	
	
# check the guess is not an integer
if [[ ! $GUESS =~ ^[0-9]+$ ]] 
then
	# if the guess is not an integer
	echo -e "\nThat is not an integer, guess again:"
else
    # count only valid integer guesses
    ((TRIES++))

	# if the guess is equal to the random number 
	if [[ $GUESS -eq $RANDOM_NUMBER ]]
	then 
		echo "You guessed it in $TRIES tries. The secret number was $RANDOM_NUMBER. Nice job!"
	# add 1 to the number of games
	NEW_GAMES=$((NO_OF_GAMES + 1))
	
	# check the user's lowest number of guess to the correct number
	# if the previous lowest_guesses is zero or the tries is less than the previous lowest_guesses 
    	if [[ -z $LOWEST_GUESSES || $TRIES -lt $LOWEST_GUESSES ]]
    	then
		# store the number of tries as new_best
      		NEW_BEST=$TRIES
    	else
		# store the existing lowest_guesses as the new_best
      		NEW_BEST=$LOWEST_GUESSES
    	fi

	# update the user with the the no_of_games and lowest_guess
    	UPDATE_USER=$($PSQL "UPDATE users SET no_of_games = $NEW_GAMES, lowest_guesses = $NEW_BEST WHERE username='$ESCAPED_USERNAME'")
	
	#end the while loop
   	break

	# if the guess is greater than the random number
	elif [[ $GUESS -gt $RANDOM_NUMBER ]]
	then 
		echo -e "\nIt's lower than that, guess again:"

	# if the guess is less than the random number 
	elif [[ $GUESS -lt $RANDOM_NUMBER ]]
	then 
		echo -e "\nIt's higher than that, guess again:"
	fi
fi
done 
