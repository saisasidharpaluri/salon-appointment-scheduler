#!/bin/bash
PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only -c"

display_services(){
  if [[ $1 ]]
  then 
    echo -e "\n$1"
  fi
  
  # Fetch services
  DISPLAY_SERVICES=$($PSQL "SELECT service_id, name FROM services")
  echo "$DISPLAY_SERVICES" | while read SERVICE_ID BAR NAME
  do 
    echo "$SERVICE_ID) $NAME"
  done

  read SERVICE_ID_SELECTED
  SERVICE_AVAILABILITY=$($PSQL "SELECT service_id FROM services WHERE service_id=$SERVICE_ID_SELECTED")

  if [[ -z $SERVICE_AVAILABILITY ]]
  then
    display_services "Chosen service is not available"
  fi
}

display_services

echo -e "\nEnter your phone number:" 
read CUSTOMER_PHONE 

# Query the customer name based on phone number
CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")

# If customer doesn't exist (the name is empty)
if [[ -z $CUSTOMER_NAME ]] 
then 
  echo -e "\nWhat is your name?" 
  read CUSTOMER_NAME
  INSERT_INTO_CUSTOMERS=$($PSQL "INSERT INTO customers(name, phone) VALUES ('$CUSTOMER_NAME', '$CUSTOMER_PHONE')")
fi

# Get the customer_id
GET_CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")

echo -e "\nEnter service time:"
read SERVICE_TIME 

# Insert the appointment
INSERT_INTO_APPOINTMENTS=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES ($GET_CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

# Get the name of the service to print in the final message
SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")

# Print the final success message
# (Note: Using $(echo $VAR) strips out the messy extra spaces that PostgreSQL adds)
echo -e "\nI have put you down for a $(echo $SERVICE_NAME) at $SERVICE_TIME, $(echo $CUSTOMER_NAME)."