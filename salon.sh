#!/bin/bash

echo -e "\n~~~~ My Salon ~~~~\n"
PSQL="psql -X --username=postgres --dbname=salon --no-align --tuples-only -c"

# Print services
initial_board () {
	if [[ -z $1 ]]
	then
		echo -e "Welcome to My Salon, how can I help you?\n"
	else
		echo -e $1
	fi
	echo "$($PSQL "SELECT service_id, name FROM services")" | sed "s/|/) /"
	read SERVICE_ID_SELECTED
	service_selection $SERVICE_ID_SELECTED
}

service_selection () {
	if [[ $1 =~ [1-3] ]]
	then
		echo "What's your phone number?"
		read CUSTOMER_PHONE
		if [[ -z $($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'") ]]
		then
			echo "I don't have a record for that phone number, what's your name?"
			read CUSTOMER_NAME
			CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME', '$CUSTOMER_PHONE')")
		fi
		NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")
		SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $1")
		echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"		
		read SERVICE_TIME
		CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
		APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $1, '$SERVICE_TIME')") 
		echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
	else	
		initial_board "\nI coul not find that service. What would you like today?"	
	fi
}

initial_board
