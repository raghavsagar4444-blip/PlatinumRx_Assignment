# Function to convert minutes into human readable time format

def convert_minutes(minutes):
    hours = minutes // 60
    remaining_minutes = minutes % 60

    # Plural formatting
    if hours > 1:
        hour_text = f"{hours} hrs"
    elif hours == 1:
        hour_text = "1 hr"
    else:
        hour_text = ""

    if remaining_minutes > 0:
        minute_text = f"{remaining_minutes} minutes"
    else:
        minute_text = ""

    if hour_text and minute_text:
        return f"{hour_text} {minute_text}"
    return hour_text or minute_text


# Testing the function
print(convert_minutes(130))  # Output: 2 hrs 10 minutes
print(convert_minutes(110))  # Output: 1 hr 50 minutes
print(convert_minutes(45))  # Output: 45 minutes
