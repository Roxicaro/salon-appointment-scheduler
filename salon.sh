#!/bin/bash
#PostgreSQL query start
PSQL="psql --username=freecodecamp --dbname=salon -t -A -q -c"

#Welcome message
echo -e "\n~~~~~ MY SALON ~~~~~"
echo -e "\nWelcome to My Salon, how can I help you?\n"

MAIN_MENU()
  {
    #Read error message if one exists
    if [[ -n $1 ]]
    then
      echo -e "\n$1"
    fi
    #Get service list
    SERVICES=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id")
    #List services in formated fashion
    echo "$SERVICES" | while IFS="| " read SERVICE_ID NAME
    do
      if [[ $SERVICE_ID =~ ^[0-9] ]] 
      then
      echo "$SERVICE_ID) $NAME"
      fi
    done

    #Get user input
    read SERVICE_ID_SELECTED
    SERVICE_CHOICE=$($PSQL "SELECT service_id FROM services WHERE service_id=$SERVICE_ID_SELECTED")
    #Validate input
    if [[ -z $SERVICE_CHOICE ]] 
      then
      MAIN_MENU "I could not find that service. What would you like today?"
    
    #Get phone number
    else
    echo -e "\nWhat's your phone number?"
    read CUSTOMER_PHONE
    #Check if phone number is already in the database
    CHECK_PHONE=$($PSQL "SELECT phone FROM customers WHERE phone='$CUSTOMER_PHONE'")
      #If not, ask for name
      if [[ -z $CHECK_PHONE ]]
        then
        echo -e "\nI don't have a record for that phone number, what's your name?"
        read CUSTOMER_NAME
        
        #Add to database
        $PSQL "INSERT INTO customers(phone,name) VALUES('$CUSTOMER_PHONE','$CUSTOMER_NAME')"
      fi
    
    #Get customer_ID
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
    #Get customer name
    CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")
    #Get service name
    SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id='$SERVICE_CHOICE'")

    #Ask for service time
    echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
    read SERVICE_TIME

    #Add appointment to database
    $PSQL "INSERT INTO appointments(customer_id,service_id,time) VALUES($CUSTOMER_ID,$SERVICE_CHOICE,'$SERVICE_TIME')"
    
    #Final message
    echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
    fi
}

MAIN_MENU