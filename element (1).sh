#!/bin/bash

# Script to query element information from periodic table database
# Usage: ./element.sh <atomic_number|symbol|name>

# Check if an argument was provided
if [[ -z "$1" ]]; then
  echo "Please provide an element as an argument."
  exit 0
fi

# Get the element data from the database
ELEMENT_ARG="$1"

# Query the database for the element
# Search by atomic_number, symbol, or name
QUERY="
SELECT 
  e.atomic_number,
  e.name,
  e.symbol,
  t.type,
  p.atomic_mass,
  p.melting_point_celsius,
  p.boiling_point_celsius
FROM elements e
JOIN properties p ON e.atomic_number = p.atomic_number
JOIN types t ON p.type_id = t.type_id
WHERE e.atomic_number::text = '$ELEMENT_ARG'
  OR e.symbol = '$ELEMENT_ARG'
  OR e.name = '$ELEMENT_ARG'
LIMIT 1;
"

RESULT=$(sudo -u postgres psql -d periodic_table -t -c "$QUERY" 2>/dev/null | tr -d ' ')

if [[ -z "$RESULT" ]]; then
  echo "I could not find that element in the database."
  exit 0
fi

# Parse the result
IFS='|' read -r ATOMIC_NUMBER NAME SYMBOL TYPE ATOMIC_MASS MELTING_POINT BOILING_POINT <<< "$RESULT"

# Trim whitespace
ATOMIC_NUMBER=$(echo "$ATOMIC_NUMBER" | xargs)
NAME=$(echo "$NAME" | xargs)
SYMBOL=$(echo "$SYMBOL" | xargs)
TYPE=$(echo "$TYPE" | xargs)
ATOMIC_MASS=$(echo "$ATOMIC_MASS" | xargs)
MELTING_POINT=$(echo "$MELTING_POINT" | xargs)
BOILING_POINT=$(echo "$BOILING_POINT" | xargs)

# Output the result
echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
