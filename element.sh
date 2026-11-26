#!/usr/bin/env bash

if [[ -z ${1:-} ]]; then
  printf 'Please provide an element as an argument.\n'
  exit 0
fi

PSQL=(psql --username=freecodecamp --dbname=periodic_table --tuples-only --no-align --field-separator='|' --set=ON_ERROR_STOP=1)
if ! result=$("${PSQL[@]}" --set="element=$1" --file=- <<'SQL'
  SELECT e.atomic_number, e.name, e.symbol, t.type, p.atomic_mass,
         p.melting_point_celsius, p.boiling_point_celsius
  FROM elements e
  JOIN properties p USING (atomic_number)
  JOIN types t USING (type_id)
  WHERE e.atomic_number::text = :'element'
     OR e.symbol = :'element'
     OR e.name = :'element'
  LIMIT 1;
SQL
); then
  exit 1
fi
if [[ -z $result ]]; then
  printf 'I could not find that element in the database.\n'
  exit 0
fi

IFS='|' read -r atomic_number name symbol type atomic_mass melting_point boiling_point <<< "$result"
printf "The element with atomic number %s is %s (%s). It's a %s, with a mass of %s amu. %s has a melting point of %s celsius and a boiling point of %s celsius.\n" \
  "$atomic_number" "$name" "$symbol" "$type" "$atomic_mass" "$name" "$melting_point" "$boiling_point"
