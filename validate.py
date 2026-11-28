"""Exercise real randomized rounds and check persisted statistics."""
import signal
import subprocess

USERNAME = "validation_fixture_123"
PSQL = ["psql", "-X", "-U", "freecodecamp", "-d", "number_guess", "-Atqc"]

def query(sql):
    return subprocess.check_output(PSQL + [sql], text=True).strip()

def play(expected_welcome, invalid_inputs):
    process = subprocess.Popen(["./number_guess.sh"], stdin=subprocess.PIPE,
                               stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                               text=True, bufsize=1)
    def line():
        signal.alarm(10)
        value = process.stdout.readline().rstrip("\n")
        signal.alarm(0)
        assert value, "Game ended before the expected prompt"
        return value
    def send(value):
        process.stdin.write(str(value) + "\n")
        process.stdin.flush()
    try:
        assert line() == "Enter your username:"
        send(USERNAME)
        assert line() == expected_welcome
        assert line() == "Guess the secret number between 1 and 1000:"
        guesses = 0
        for value, expected in invalid_inputs:
            send(value)
            guesses += 1
            assert line() == expected
        low, high = 1, 1000
        while low <= high:
            guess = (low + high) // 2
            send(guess)
            guesses += 1
            reply = line()
            if reply == "It's lower than that, guess again:":
                high = guess - 1
            elif reply == "It's higher than that, guess again:":
                low = guess + 1
            else:
                assert reply == (f"You guessed it in {guesses} tries. "
                                 f"The secret number was {guess}. Nice job!")
                process.stdin.close()
                assert process.wait(timeout=10) == 0
                assert not process.stdout.read()
                assert not process.stderr.read()
                return guesses
        raise AssertionError("Hints did not describe a number in 1..1000")
    finally:
        if process.poll() is None:
            process.kill()
            process.wait()

query(f"DELETE FROM users WHERE username='{USERNAME}';")
try:
    first = play(f"Welcome, {USERNAME}! It looks like this is your first time here.", [
        ("abc", "That is not an integer, guess again:"),
        ("2.5", "That is not an integer, guess again:"),
        ("999999999999999999999999", "It's lower than that, guess again:"),
        ("-1", "It's higher than that, guess again:"),
        ("0", "It's higher than that, guess again:")])
    second = play(f"Welcome back, {USERNAME}! You have played 1 games, and your best game took {first} guesses.", [])
    third = play(f"Welcome back, {USERNAME}! You have played 2 games, and your best game took {min(first, second)} guesses.", [])
    stored = query(f"SELECT COUNT(*), MIN(guesses) FROM games JOIN users USING(user_id) WHERE username='{USERNAME}';")
    assert stored == f"3|{min(first, second, third)}"
    print("Validation passed: randomized rounds, input validation, returning user, and saved records.")
finally:
    query(f"DELETE FROM users WHERE username='{USERNAME}';")
