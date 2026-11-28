# Number Guessing Game

A Bash and PostgreSQL practice project for the freeCodeCamp Relational Databases curriculum.

Developed with AI assistance. The source and validation steps are included for study and review.

## Run

Requires Bash and PostgreSQL with a local freecodecamp database role. Restore into a disposable practice environment; the dump contains DROP/CREATE commands for number_guess.

```sh
psql -X -U postgres < number_guess.sql
chmod +x number_guess.sh
./number_guess.sh
python3 validate.py
```

The game generates an independent secret from 1 to 1000, accepts integer guesses, and stores completed rounds. Returning users see their total games and fewest guesses. Usernames may contain up to 22 characters. The validator plays three real rounds using the printed hints and removes only its own fixture user. Any test usernames in the exported database are fictional learning fixtures.

schema.sql documents the initial schema. number_guess.sql is the complete PostgreSQL export. Local Git history is preserved separately in the study backup.
