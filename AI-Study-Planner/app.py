from flask import Flask, request, jsonify
from flask_cors import CORS

app = Flask(__name__)
CORS(app)

@app.route('/')
def home():
    return "AI Study Planner Backend Running!"


@app.route('/generate-plan', methods=['POST'])
def generate_plan():

    data = request.json

    subjects = data['subjects']

    study_hours_per_day = data['study_hours_per_day']

    start_hour = data['start_hour']

    plan = []

    total_priority = 0

    # Calculate priority scores
    for subject in subjects:

        score = (
            subject['difficulty']
            * (11 - subject['confidence'])
        ) / (subject['days_remaining'] + 1)

        total_priority += score

        plan.append({

            "subject": subject['name'],

            "priority_score": round(score, 2),

            "difficulty": subject['difficulty'],

            "confidence": subject['confidence'],

            "days_remaining": subject['days_remaining']

        })

    # Allocate study hours
    for item in plan:

        allocated_hours = (
            item['priority_score'] / total_priority
        ) * study_hours_per_day

        item['allocated_hours'] = round(
            allocated_hours, 1
        )

        # AI Priority Labels
        if item['priority_score'] >= 7:
            item['priority_label'] = "High"

        elif item['priority_score'] >= 4:
            item['priority_label'] = "Medium"

        else:
            item['priority_label'] = "Low"

    # Sort highest priority first
    plan.sort(
        key=lambda x: x['priority_score'],
        reverse=True
    )

    # Generate AI Recommendation
    top_subject = plan[0]['subject']

    recommendation = (
        f"You should focus more on {top_subject} "
        f"because it has the highest priority score."
    )

    # Generate Pomodoro Timetable
    timetable = []

    current_hour = start_hour

    current_minute = 0

    for item in plan:

        sessions = round(item['allocated_hours'])

        # Minimum 1 session
        if sessions <= 0:
            sessions = 1

        for session in range(sessions):

            # Study session start
            study_start_hour = current_hour
            study_start_minute = current_minute

            # Study = 50 mins
            study_end_hour = current_hour
            study_end_minute = current_minute + 50

            if study_end_minute >= 60:

                study_end_hour += 1
                study_end_minute -= 60

            timetable.append({

                "subject": item['subject'],

                "type": "Study",

                "priority":
                    item['priority_label'],

                "start":
                    f"{study_start_hour}:{str(study_start_minute).zfill(2)}",

                "end":
                    f"{study_end_hour}:{str(study_end_minute).zfill(2)}"

            })

            # Break start
            break_start_hour = study_end_hour
            break_start_minute = study_end_minute

            # Break = 10 mins
            break_end_hour = break_start_hour
            break_end_minute = break_start_minute + 10

            if break_end_minute >= 60:

                break_end_hour += 1
                break_end_minute -= 60

            timetable.append({

                "subject": "Break",

                "type": "Break",

                "priority": "-",

                "start":
                    f"{break_start_hour}:{str(break_start_minute).zfill(2)}",

                "end":
                    f"{break_end_hour}:{str(break_end_minute).zfill(2)}"

            })

            # Update current time
            current_hour = break_end_hour
            current_minute = break_end_minute

    return jsonify({

        "study_plan": plan,

        "recommendation": recommendation,

        "timetable": timetable

    })


if __name__ == '__main__':
    app.run(debug=True)