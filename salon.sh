#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=salon -t -c "

echo -e "\n~~ Salon Appointment Scheduler ~~\n" 

GET_SERVICES=$($PSQL "SELECT service_id,name FROM services ORDER BY service_id")

LIST_SERVICES(){
  # If returned to Beginning
  if [[ $1 ]]
  then
    echo -e "\n$1\n"
  fi
  # List services
  echo Which service are you looking for?
  echo "$GET_SERVICES" | while read SERVICE_ID BAR NAME
  do
    echo "$SERVICE_ID) $NAME"
  done

  read SERVICE_ID_SELECTED

  # Compare input with available services
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")
  # If no match
  if [[ -z $SERVICE_NAME ]]
  then
    # List services again
    LIST_SERVICES "That service is not available"
  else
    # Ask for phone number
    echo -e "\nWhat is your phone number?"
    read CUSTOMER_PHONE

    # Check for customer
    CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")
    # If no customer
    if [[ -z $CUSTOMER_NAME ]]
    then
      # Ask for customer name
      echo -e "\nWhat is your name?"
      read CUSTOMER_NAME
      
      # Insert new customer
      INSERT_NEW_CUSTOMER=$($PSQL "INSERT INTO customers(name,phone) VALUES ('$CUSTOMER_NAME','$CUSTOMER_PHONE')")
    fi
    # Ask for time
    echo -e "\nWhat time are you available?"
    read SERVICE_TIME

    # Get customer_id and Insert appointment
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
    INSERT_APPOINTMENT=$($PSQL "INSERT INTO appointments(customer_id,service_id,time) VALUES ($CUSTOMER_ID,$SERVICE_ID_SELECTED,'$SERVICE_TIME')")
    # Feedback message
    echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
  fi
}

LIST_SERVICES

