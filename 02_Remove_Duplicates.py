# Program to remove duplicate characters from a string using loop

def remove_duplicates(input_string):
    result = ""
    for char in input_string:
        if char not in result:  # Check if character already exists
            result += char
    return result


# Testing the function
print(remove_duplicates("banana"))    # Output: ban
print(remove_duplicates("mississippi"))  # Output: misp
print(remove_duplicates("hello world"))  # Output: helo wrd
