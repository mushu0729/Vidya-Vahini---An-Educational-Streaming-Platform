from fileinput import filename
from flask import Flask, render_template, request, redirect,abort, session, url_for, flash, jsonify, send_from_directory, Response, stream_with_context,  Blueprint
from werkzeug.security import generate_password_hash, check_password_hash
from authlib.integrations.flask_client import OAuth
import mysql.connector
import os, re, json, time, threading, random, re
import whisper
from transformers import pipeline
from werkzeug.utils import secure_filename
from moviepy.editor import VideoFileClip
from rapidfuzz import fuzz, process
import subprocess
import shutil
from datetime import datetime
import random, string
from datetime import datetime
from decimal import Decimal
import requests
from flask import Response

app = Flask(__name__)
app.secret_key = "YOUR_SECRET_KEY"

PROFILE_UPLOAD_FOLDER = "static/uploads/profile"
VIDEO_UPLOAD_FOLDER = "static/uploads/videos"

os.makedirs(PROFILE_UPLOAD_FOLDER, exist_ok=True)
os.makedirs(VIDEO_UPLOAD_FOLDER, exist_ok=True)

app.config["PROFILE_UPLOAD_FOLDER"] = PROFILE_UPLOAD_FOLDER
app.config["VIDEO_UPLOAD_FOLDER"] = VIDEO_UPLOAD_FOLDER

ALLOWED_EXTENSIONS = {"mp4", "avi", "mov", "mkv"}

def allowed_file(filename):
    return "." in filename and filename.rsplit(".", 1)[1].lower() in ALLOWED_EXTENSIONS


# --- NEW: Progress tracker ---
progress_tracker = {}   # {video_id: percent}

# --- Background task storage ---
progress_map = {}

# ---------- AI QUIZ PIPELINE ----------
import re, random, mysql.connector
from transformers import pipeline
import whisper

# Difficulty classifier
def classify_difficulty(q: str) -> str:
    q = q.lower()
    if any(k in q for k in ["analyze","evaluate","justify","prove","derive"]): return "Hard"
    if any(k in q for k in ["explain","compare","describe","summarize"]): return "Medium"
    return "Easy"

def generate_questions(summary, n_questions=10, debug=False):
    """
    Generate high-quality Q&A pairs from video summary text
    using valhalla/t5-base-qg-hl (requires internet).
    """
    print("🔧 Using model: valhalla/t5-base-qg-hl")

    qg = pipeline("text2text-generation", model="valhalla/t5-base-qg-hl", device=-1)

    # The model expects highlighted answer spans marked with <hl>
    # We'll heuristically pick 2-3 phrases from the summary for diversity.
    sentences = re.split(r'[.?!]', summary)
    chosen = [s.strip() for s in sentences if s.strip()][:n_questions]
    if not chosen:
        chosen = [summary]

    questions = []
    for i, sent in enumerate(chosen[:n_questions]):
        # highlight a random phrase from the sentence
        words = sent.split()
        if len(words) > 4:
            start = random.randint(0, max(0, len(words)-4))
            end = min(len(words), start + random.randint(2, 4))
            highlighted = " ".join(words[:start]) + " <hl> " + " ".join(words[start:end]) + " <hl> " + " ".join(words[end:])
        else:
            highlighted = "<hl> " + sent + " <hl>"

        prompt = f"generate question: {highlighted}"
        try:
            out = qg(prompt, max_length=128, num_beams=6, num_return_sequences=1)
            question_text = out[0]["generated_text"].strip()
        except Exception as e:
            print("⚠️ Generation failed for sentence:", e)
            continue

        # Extract a plausible answer (the highlighted part)
        answer_text = " ".join(words[start:end]) if len(words) > 4 else sent

        # Generate some distractor options from other sentences
        all_words = summary.split()
        distractors = []
        while len(distractors) < 3 and len(all_words) >= 3:
            sample = " ".join(random.sample(all_words, 3))
            if sample != answer_text and sample not in distractors:
                distractors.append(sample)
        opts = [answer_text] + distractors
        random.shuffle(opts)
        correct = "ABCD"[opts.index(answer_text)]

        questions.append({
            "question": question_text if question_text.endswith("?") else question_text + "?",
            "opts": opts,
            "correct": correct,
            "answer_text": answer_text
        })

    if debug:
        print("Generated questions:", questions)
    return questions


# Auto-generate quiz based on video duration
def auto_generate_quiz(video_id, video_path, user_id=None):
    """
    Generates a quiz for a video.
    - video_id: ID of the uploaded video
    - video_path: path to the video file
    - user_id: optional, only if you want to associate quiz with a specific user
    """
    try:
        db = mysql.connector.connect(host="localhost", user="root", password="", port=3307, database="vidya vahini")
        cur = db.cursor(dictionary=True)
        print(f"🎓 Generating quiz for video {video_id}" + (f" (user {user_id})" if user_id else ""))

        # Load and transcribe video
        model = whisper.load_model("small")
        result = model.transcribe(video_path)
        transcript = result["text"]
        duration = result.get("duration", None)  # seconds, if available

        # Decide number of questions based on duration (1 question per 60 seconds, min 5, max 20)
        n_questions = max(5, min(20, round(duration / 60))) if duration else 10

        # Summarize
        summarizer = pipeline("summarization", model="t5-small")
        summary = summarizer(transcript[:3000], max_new_tokens=60, min_length=30, do_sample=False)[0]["summary_text"]

          # Generate questions
        questions_list = generate_questions(summary, n_questions=n_questions)
        print(f"🔎 Generated {len(questions_list)} questions (requested {n_questions})")

        inserted = 0
        for q in questions_list:
            try:
                cur.execute("""
                    INSERT INTO quiz_questions
                    (video_id, question, opt_a, opt_b, opt_c, opt_d, correct, answer_text, difficulty)
                    VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s)
                """, (
                    video_id, q["question"], q["opts"][0], q["opts"][1],
                    q["opts"][2], q["opts"][3], q["correct"], q["answer_text"],
                    classify_difficulty(q["question"])
                ))
                inserted += 1
            except Exception as ie:
                print("Insert failed for question:", q["question"], "error:", ie)

        db.commit()
        print(f"✅ Quiz generated: attempted {len(questions_list)} inserts, succeeded {inserted} for video {video_id}")
    except Exception as e:
        print("❌ Quiz generation failed:", e)
    finally:
        cur.close()
        db.close()


# ---------------- DATABASE CONNECTION ----------------

# MySQL connection
conn = mysql.connector.connect(
    host="localhost",
    user="root",
    port=3307,
    password="",
    database="vidya vahini"
)
cursor = conn.cursor(dictionary=True)

# OAuth setup
oauth = OAuth(app)
google = oauth.register(
    name='google',
    client_id='',
    client_secret='',
    server_metadata_url='https://accounts.google.com/.well-known/openid-configuration',
    client_kwargs={'scope': 'openid email profile'},
)

# ---------------- HOME ----------------
@app.route("/")
def homepage():
    # Latest uploads
    cursor.execute("""
        SELECT l.*, 
               u.name AS user_name, 
               u.profile_pic AS user_pic,
               (SELECT COUNT(*) FROM video_views v WHERE v.video_id = l.id) as views
        FROM lectures l
        JOIN users u ON l.user_id = u.id
        ORDER BY l.created_at DESC
        LIMIT 12
    """)
    latest_videos = cursor.fetchall()

    # Recommended (most liked OR random pick)
    cursor.execute("""
        SELECT l.*, 
               u.name AS user_name, 
               u.profile_pic AS user_pic,
               (SELECT COUNT(*) FROM video_views v WHERE v.video_id = l.id) as views,
               (SELECT COUNT(*) FROM video_likes vl WHERE vl.video_id = l.id AND vl.reaction='like') as likes
        FROM lectures l
        JOIN users u ON l.user_id = u.id
        ORDER BY likes DESC, views DESC
        LIMIT 12
    """)
    recommended_videos = cursor.fetchall()

    return render_template("home.html",
                           latest_videos=latest_videos,
                           recommended_videos=recommended_videos,
                           logged_in=("user_id" in session))


# ---------------- SIGNUP ----------------
@app.route("/signup", methods=["GET", "POST"])
def signup():
    if request.method == "POST":
        name = request.form["name"]
        email = request.form["email"]
        password = request.form["password"]
        hashed_password = generate_password_hash(password)

        cursor.execute("SELECT * FROM users WHERE email=%s", (email,))
        user = cursor.fetchone()
        if user:
            flash("Email already registered. Please login.", "danger")
            return redirect("/login")

        cursor.execute(
            "INSERT INTO users (name,email,password) VALUES (%s,%s,%s)",
            (name, email, hashed_password)
        )
        conn.commit()
        flash("Signup successful! Please login.", "success")
        return redirect("/login")

    return render_template("signup.html")

# ---------------- LOGIN ----------------
@app.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        email = request.form["email"]
        password = request.form["password"]

        cursor.execute("SELECT * FROM users WHERE email=%s", (email,))
        user = cursor.fetchone()
        if user and user["password"] and check_password_hash(user["password"], password):
            session["user_id"] = user["id"]
            session["user_name"] = user["name"]
            return redirect("/profile")
        else:
            flash("Invalid credentials", "danger")
    return render_template("login.html")

# ---------------- LOGOUT ----------------
@app.route("/logout")
def logout():
    session.clear()
    return redirect("/login")

# ---------------- GOOGLE OAUTH LOGIN ----------------
@app.route("/login/google")
def google_login():
    redirect_uri = url_for('google_authorize', _external=True)
    return google.authorize_redirect(redirect_uri)

@app.route("/authorize/google")
def google_authorize():
    token = google.authorize_access_token()
    user_info = google.get('https://openidconnect.googleapis.com/v1/userinfo').json()
    email = user_info['email']

    cursor.execute("SELECT * FROM users WHERE email=%s", (email,))
    user = cursor.fetchone()

    if user:
        session['user_id'] = user['id']
        session['user_name'] = user['name']
    else:
        cursor.execute(
            """
            INSERT INTO users 
            (name, email, profile_pic, oauth_provider, oauth_id, verified)
            VALUES (%s, %s, %s, %s, %s, %s)
            """,
            (
                user_info['name'], 
                email, 
                user_info.get('picture'), 
                'google', 
                user_info['sub'],  
                1  
            )
        )
        conn.commit()
        cursor.execute("SELECT * FROM users WHERE email=%s", (email,))
        user = cursor.fetchone()
        session['user_id'] = user['id']
        session['user_name'] = user['name']

    return redirect("/profile")


# ---------------- PROFILE ----------------
@app.route("/profile")
def profile():
    if "user_id" not in session:
        return redirect("/login")

    # Show your own profile by default, or another user's if ?id= passed
    user_id = request.args.get("id", session["user_id"])
    cursor.execute("SELECT * FROM users WHERE id=%s", (user_id,))
    user = cursor.fetchone()

    if not user:
        flash("User not found", "danger")
        return redirect(url_for("profile"))

    # Count followers
    cursor.execute("SELECT COUNT(*) as count FROM followers WHERE followed_id=%s", (user_id,))
    followers_count = cursor.fetchone()["count"]

    # Count following
    cursor.execute("SELECT COUNT(*) as count FROM followers WHERE follower_id=%s", (user_id,))
    following_count = cursor.fetchone()["count"]

    # Followers list (who follows this user)
    cursor.execute("""
        SELECT u.id, u.name, u.profile_pic 
        FROM followers f
        JOIN users u ON f.follower_id = u.id
        WHERE f.followed_id = %s
    """, (user_id,))
    followers_list = cursor.fetchall()

    # Following list (who this user follows)
    cursor.execute("""
        SELECT u.id, u.name, u.profile_pic 
        FROM followers f
        JOIN users u ON f.followed_id = u.id
        WHERE f.follower_id = %s
    """, (user_id,))
    following_list = cursor.fetchall()

    # Check if *current logged-in user* follows this profile
    is_following = False
    if str(user_id) != str(session["user_id"]):  
        cursor.execute("""
            SELECT 1 FROM followers 
            WHERE follower_id=%s AND followed_id=%s
        """, (session["user_id"], user_id))
        is_following = cursor.fetchone() is not None

    # --- Lectures ---
    cursor.execute("SELECT * FROM lectures WHERE user_id=%s ORDER BY created_at DESC", (user_id,))
    lectures = cursor.fetchall()

    # --- Lectures with view counts ---
    cursor.execute("""
        SELECT l.*, 
               (SELECT COUNT(*) FROM video_views v WHERE v.video_id = l.id) as views
        FROM lectures l
        WHERE l.user_id=%s 
        ORDER BY l.created_at DESC
    """, (user_id,))
    lectures = cursor.fetchall()

    # --- Notes (NEW) ---
    cursor.execute("""
        SELECT id, title, description, filename, filepath, uploaded_at
        FROM notes
        WHERE user_id = %s
        ORDER BY uploaded_at DESC
    """, (user_id,))
    notes = cursor.fetchall()

    return render_template(
        "profile.html",
        user=user,
        followers_count=followers_count,
        following_count=following_count,
        followers_list=followers_list,
        following_list=following_list,
        lectures=lectures,
        notes=notes,  # ✅ added this line
        is_following=is_following
    )


# ---------------- EDIT PROFILE ----------------
@app.route("/profile/edit", methods=["GET", "POST"])
def edit_profile():
    if "user_id" not in session:
        return redirect("/login")

    cursor.execute("SELECT * FROM users WHERE id=%s", (session["user_id"],))
    user = cursor.fetchone()

    if request.method == "POST":
        name = request.form["name"]
        qualification = request.form["qualification"]

        file = request.files.get("profile_pic")
        profile_pic = user["profile_pic"]

        if file and file.filename:
            filename = secure_filename(f"user_{session['user_id']}_{file.filename}")
            filepath = os.path.join(app.config["PROFILE_UPLOAD_FOLDER"], filename)
            file.save(filepath)
            profile_pic = url_for("static", filename=f"uploads/profile/{filename}")

        cursor.execute(
            "UPDATE users SET name=%s, qualification=%s, profile_pic=%s WHERE id=%s",
            (name, qualification, profile_pic, session["user_id"])
        )
        conn.commit()

        flash("Profile updated successfully!", "success")
        return redirect("/profile")

    return render_template("edit_profile.html", user=user)

# ---------------- FOLLOW / UNFOLLOW ----------------
@app.route("/follow/<int:user_id>")
def follow(user_id):
    if "user_id" not in session:
        return redirect("/login")

    if user_id == session["user_id"]:
        flash("You cannot follow yourself.", "warning")
        return redirect(url_for("profile", id=user_id))

    cursor.execute(
        "INSERT IGNORE INTO followers (follower_id, followed_id) VALUES (%s, %s)",
        (session["user_id"], user_id)
    )
    conn.commit()
    flash("You are now following this user!", "success")
    return redirect(url_for("profile", id=user_id))

@app.route("/unfollow/<int:user_id>")
def unfollow(user_id):
    if "user_id" not in session:
        return redirect("/login")

    cursor.execute(
        "DELETE FROM followers WHERE follower_id=%s AND followed_id=%s",
        (session["user_id"], user_id)
    )
    conn.commit()
    flash("You unfollowed this user.", "info")
    return redirect(url_for("profile", id=user_id))

@app.route("/search")
def search():
    if "user_id" not in session:
        return redirect("/login")
    
    query = request.args.get("q", "").strip()
    users, videos, notes, comments = [], [], [], []

    if query:
        like_pattern = f"%{query}%"

        # ---- Search Users ----
        cursor.execute("""
            SELECT id, name, email, profile_pic, 'user' as type
            FROM users 
            WHERE LOWER(name) LIKE LOWER(%s) 
               OR LOWER(email) LIKE LOWER(%s)
        """, (like_pattern, like_pattern))
        users = cursor.fetchall()

        # ---- Search Lectures (Videos) ----
        cursor.execute("""
            SELECT l.id, l.title, l.description, l.video_path, l.duration, 
                   u.name as uploader, u.profile_pic, 'video' as type
            FROM lectures l
            JOIN users u ON l.user_id = u.id
            WHERE LOWER(l.title) LIKE LOWER(%s) 
               OR LOWER(l.description) LIKE LOWER(%s) 
               OR LOWER(u.name) LIKE LOWER(%s)
        """, (like_pattern, like_pattern, like_pattern))
        videos = cursor.fetchall()

        # ---- Search Notes ----
        cursor.execute("""
            SELECT n.id, n.title, n.description, n.filename, n.filepath, n.uploaded_at,
                   u.name as uploader, u.profile_pic, 'note' as type
            FROM notes n
            JOIN users u ON n.user_id = u.id
            WHERE LOWER(COALESCE(n.title, n.filename)) LIKE LOWER(%s)
               OR LOWER(COALESCE(n.description, '')) LIKE LOWER(%s)
               OR LOWER(u.name) LIKE LOWER(%s)
        """, (like_pattern, like_pattern, like_pattern))
        notes = cursor.fetchall()

        # ---- Search Comments ----
        cursor.execute("""
            SELECT vc.id, vc.comment, vc.video_id, u.name as commenter, u.profile_pic, 'comment' as type
            FROM video_comments vc
            JOIN users u ON vc.user_id = u.id
            WHERE LOWER(vc.comment) LIKE LOWER(%s)
        """, (like_pattern,))
        comments = cursor.fetchall()

    return render_template(
        "search_results.html", 
        query=query, 
        users=users, 
        videos=videos, 
        notes=notes,
        comments=comments
    )



def process_video(filepath, filename, video_id, user_id):
    try:
        base_name, ext = os.path.splitext(filename)
        # Only 360p and 380p MP4 renditions
        resolutions = [
            (360, f"{base_name}_360p{ext}"),
            (380, f"{base_name}_380p{ext}")
        ]

        step = 100 // (len(resolutions) + 2)  # +1 for HLS +1 for thumbnail
        current = 0
        outputs = {}

        # --- Generate MP4 renditions ---
        for res, out in resolutions:
            try:
                subprocess.run([
                    "ffmpeg", "-i", filepath,
                    "-vf", f"scale=-2:{res}",
                    "-c:v", "libx264", "-crf", "23", "-preset", "fast",
                    "-c:a", "aac", "-strict", "experimental",
                    os.path.join(app.config["VIDEO_UPLOAD_FOLDER"], out)
                ], check=True)
                outputs[res] = out
            except Exception as e:
                print(f"FFmpeg failed for {res}p:", e)
            current += step
            progress_tracker[video_id] = current

        # --- Generate HLS renditions ---
        hls_folder = f"hls_user_{user_id}_video_{video_id}"
        hls_output_dir = os.path.join(app.config["VIDEO_UPLOAD_FOLDER"], hls_folder)
        os.makedirs(hls_output_dir, exist_ok=True)

        master_playlist = []
        # Only 360p and 380p HLS
        renditions = [
            {"name": "380p", "scale": "640:380", "bitrate": "1400k"},
            {"name": "360p", "scale": "640:360", "bitrate": "1200k"},
        ]

        for r in renditions:
            out_playlist = os.path.join(hls_output_dir, f"{r['name']}.m3u8")
            subprocess.run([
                "ffmpeg", "-i", filepath,
                "-vf", f"scale={r['scale']}",
                "-c:a", "aac", "-ar", "48000", "-b:a", "128k",
                "-c:v", "h264", "-profile:v", "main", "-crf", "20",
                "-g", "48", "-keyint_min", "48",
                "-b:v", r["bitrate"], "-maxrate", r["bitrate"],
                "-bufsize", str(int(int(r["bitrate"].replace('k',''))*2))+"k",
                "-hls_time", "6",
                "-hls_segment_filename", os.path.join(hls_output_dir, f"{r['name']}_%03d.ts"),
                "-hls_playlist_type", "vod",
                out_playlist
            ], check=True)

            bandwidth = int(r["bitrate"].replace("k", "")) * 1000
            resolution = r["scale"].replace(":", "x")
            master_playlist.append(
                f"#EXT-X-STREAM-INF:BANDWIDTH={bandwidth},RESOLUTION={resolution}\n{r['name']}.m3u8\n"
            )

        with open(os.path.join(hls_output_dir, "master.m3u8"), "w") as f:
            f.write("#EXTM3U\n" + "".join(master_playlist))

        current += step
        progress_tracker[video_id] = current

        # --- Thumbnail ---
        cursor.execute("SELECT thumbnail FROM lectures WHERE id=%s", (video_id,))
        row = cursor.fetchone()
        thumbnail_rel = row["thumbnail"] if row and row["thumbnail"] else None

        if not thumbnail_rel:
            thumb_name = f"thumb_{video_id}.jpg"
            thumb_path = os.path.join(app.config["VIDEO_UPLOAD_FOLDER"], thumb_name)
            try:
                subprocess.run([
                    "ffmpeg", "-ss", "00:00:01", "-i", filepath,
                    "-frames:v", "1", "-q:v", "2", "-y", thumb_path
                ], check=True)
                thumbnail_rel = f"uploads/videos/{thumb_name}"
            except Exception as e:
                print("Thumbnail generation failed:", e)
                thumbnail_rel = None

        current += step
        progress_tracker[video_id] = current

        # --- Update DB ---
        cursor.execute("""
            UPDATE lectures
            SET video_360p=%s, video_380p=%s,
                hls_master=%s, thumbnail=%s
            WHERE id=%s
        """, (
            outputs.get(360),
            outputs.get(380),
            f"uploads/videos/{hls_folder}/master.m3u8",
            thumbnail_rel,
            video_id
        ))
        conn.commit()

        progress_tracker[video_id] = 100

    except Exception as e:
        print("Processing error:", e)
        progress_tracker[video_id] = -1

    # Trigger quiz generation
    video_full_path = os.path.join(app.config["VIDEO_UPLOAD_FOLDER"], filename)
    threading.Thread(target=auto_generate_quiz, args=(video_id, video_full_path)).start()


# --- Show Upload Page (GET) ---
@app.route("/upload_lecture", methods=["GET"])
def upload_lecture_page():
    if "user_id" not in session:
        return redirect(url_for("login"))
    return render_template("upload_lecture.html")


# --- Handle Upload (POST via AJAX) ---
@app.route("/upload_lecture", methods=["POST"])
def upload_lecture():
    if "user_id" not in session:
        return jsonify({"status": "error", "message": "Login required"}), 403

    title = request.form.get("title")
    description = request.form.get("description")
    file = request.files.get("video")
    thumb_file = request.files.get("thumbnail")  # ✅ new

    if not (file and allowed_file(file.filename)):
        return jsonify({"status": "error", "message": "Invalid file type"}), 400

    try:
        filename = secure_filename(f"user_{session['user_id']}_{file.filename}")
        filepath = os.path.join(app.config["VIDEO_UPLOAD_FOLDER"], filename)
        file.save(filepath)

        # --- Extract duration ---
        try:
            clip = VideoFileClip(filepath)
            duration_seconds = int(clip.duration)
            minutes, seconds = divmod(duration_seconds, 60)
            duration = f"{minutes}:{seconds:02d}"
            clip.close()
        except Exception:
            duration = "0:00"

        # --- Handle Thumbnail Upload ---
        thumbnail_rel = None
        if thumb_file and thumb_file.filename:  # ✅ if user uploaded custom thumbnail
            thumb_name = secure_filename(f"thumb_{session['user_id']}_{int(time.time())}_{thumb_file.filename}")
            thumb_path = os.path.join(app.config["VIDEO_UPLOAD_FOLDER"], thumb_name)
            thumb_file.save(thumb_path)
            thumbnail_rel = f"uploads/videos/{thumb_name}"

        # Insert DB row (thumbnail may be None for now)
        cursor.execute("""
            INSERT INTO lectures (user_id, title, description, video_path, duration,
                                  video_480p, video_720p, video_1080p,
                                  caption_file, hls_master, thumbnail)
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
        """, (session["user_id"], title, description, filename, duration,
              None, None, None, None, None, thumbnail_rel))
        conn.commit()
        video_id = cursor.lastrowid

        # init tracker
        progress_tracker[video_id] = 0

        # run background thread
        threading.Thread(
            target=process_video,
            args=(filepath, filename, video_id, session["user_id"])
        ).start()

        return jsonify({
            "status": "success",
            "video_id": video_id,
            "thumbnail": thumbnail_rel  # ✅ return if exists
        })

    except Exception as e:
        print("Upload error:", e)
        return jsonify({"status": "error", "message": "Upload failed"}), 500

@app.route("/video/<int:video_id>/react", methods=["POST"])
def video_react(video_id):
    user_id = session.get("user_id")
    if not user_id:
        return jsonify({"status": "error", "message": "Login required"}), 401

    data = request.get_json(silent=True) or {}
    reaction = data.get("reaction")

    if reaction not in ["like", "dislike"]:
        return jsonify({"status": "error", "message": "Invalid reaction"}), 400

    # Insert or update user reaction in video_likes
    cursor.execute("""
        INSERT INTO video_likes (video_id, user_id, reaction)
        VALUES (%s, %s, %s)
        ON DUPLICATE KEY UPDATE reaction = VALUES(reaction)
    """, (video_id, user_id, reaction))
    conn.commit()

    # Count likes/dislikes
    cursor.execute("""
        SELECT 
            SUM(reaction='like') AS likes,
            SUM(reaction='dislike') AS dislikes
        FROM video_likes
        WHERE video_id=%s
    """, (video_id,))
    counts = cursor.fetchone()

    return jsonify({
        "status": "success",
        "likes": counts["likes"] or 0,
        "dislikes": counts["dislikes"] or 0,
        "user_reaction": reaction
    })

# --- SSE Endpoint for Progress ---
@app.route("/progress_stream/<int:video_id>")
def progress_stream(video_id):
    def generate():
        last = -1
        while True:
            time.sleep(1)
            percent = progress_tracker.get(video_id, 0)
            stage = "processing"
            done = False
            error = None

            if percent >= 100:
                done = True
            if percent == -1:
                error = "Processing failed"

            data = {"percent": percent, "stage": stage, "done": done, "error": error}
            if percent != last:
                yield f"data: {json.dumps(data)}\n\n"
                last = percent
            if done or error:
                break

    return Response(stream_with_context(generate()), mimetype="text/event-stream")


# ---------------- STUDIO DASHBOARD ----------------
@app.route("/studio")
def studio_dashboard():
    if "user_id" not in session:
        return redirect(url_for("login"))
    
    user_id = session["user_id"]

    # --- Basic Stats ---
    cursor.execute("SELECT COUNT(*) as total FROM lectures WHERE user_id=%s", (user_id,))
    total_videos = cursor.fetchone()["total"]

    cursor.execute("SELECT COUNT(*) as total FROM followers WHERE followed_id=%s", (user_id,))
    total_followers = cursor.fetchone()["total"]

    cursor.execute("SELECT COUNT(*) as total FROM followers WHERE follower_id=%s", (user_id,))
    total_following = cursor.fetchone()["total"]

    # --- Overall Analytics ---
    cursor.execute("""
        SELECT COUNT(*) as total_views
        FROM video_views v
        JOIN lectures l ON v.video_id = l.id
        WHERE l.user_id = %s
    """, (user_id,))
    total_views = cursor.fetchone()["total_views"]

    cursor.execute("""
        SELECT COUNT(*) as total_likes
        FROM video_likes v
        JOIN lectures l ON v.video_id = l.id
        WHERE l.user_id = %s AND v.reaction='like'
    """, (user_id,))
    total_likes = cursor.fetchone()["total_likes"]

    cursor.execute("""
        SELECT COUNT(*) as total_comments
        FROM video_comments v
        JOIN lectures l ON v.video_id = l.id
        WHERE l.user_id = %s
    """, (user_id,))
    total_comments = cursor.fetchone()["total_comments"]

    # --- Views trend ---
    cursor.execute("""
        SELECT DATE(v.created_at) as date, COUNT(*) as count
        FROM video_views v
        JOIN lectures l ON v.video_id = l.id
        WHERE l.user_id=%s
        GROUP BY DATE(v.created_at)
        ORDER BY date
    """, (user_id,))
    view_rows = cursor.fetchall()
    dates = [r["date"].strftime("%b %d") for r in view_rows]
    views_over_time = [r["count"] for r in view_rows]

    # --- Likes trend ---
    cursor.execute("""
        SELECT DATE(v.created_at) as date, COUNT(*) as count
        FROM video_likes v
        JOIN lectures l ON v.video_id = l.id
        WHERE l.user_id=%s AND v.reaction='like'
        GROUP BY DATE(v.created_at)
        ORDER BY date
    """, (user_id,))
    like_rows = cursor.fetchall()
    likes_over_time = [r["count"] for r in like_rows]

    # --- Comments trend ---
    cursor.execute("""
        SELECT DATE(v.created_at) as date, COUNT(*) as count
        FROM video_comments v
        JOIN lectures l ON v.video_id = l.id
        WHERE l.user_id=%s
        GROUP BY DATE(v.created_at)
        ORDER BY date
    """, (user_id,))
    comment_rows = cursor.fetchall()
    comments_over_time = [r["count"] for r in comment_rows]

    # --- All videos for table ---
    cursor.execute("SELECT * FROM lectures WHERE user_id=%s ORDER BY created_at DESC", (user_id,))
    videos = cursor.fetchall()

    channel_analytics = {
        "views": total_views,
        "likes": total_likes,
        "comments": total_comments,
        "dates": dates,
        "views_over_time": views_over_time,
        "likes_over_time": likes_over_time,
        "comments_over_time": comments_over_time
    }

    # --- Notes from database ---
    cursor.execute("""
        SELECT id, title, description, filename, filepath, uploaded_at 
        FROM notes
        WHERE user_id=%s
        ORDER BY uploaded_at DESC
    """, (user_id,))
    notes = cursor.fetchall()

    # Total notes uploaded by this user
    cursor.execute("SELECT COUNT(*) as total FROM notes WHERE user_id=%s", (user_id,))
    total_notes = cursor.fetchone()["total"]


    return render_template(
        "studio/dashboard.html",
        total_videos=total_videos,
        total_followers=total_followers,
        total_following=total_following,
        total_views=total_views,
        total_likes=total_likes,
        total_comments=total_comments,
        videos=videos,
        channel_analytics=channel_analytics, 
        total_notes=total_notes,
        notes=notes
    )


# ---------------- STUDIO CONTENT ----------------
@app.route("/studio/content")
def studio_content():
    if "user_id" not in session:
        return redirect(url_for("login"))

    user_id = session["user_id"]

    cursor.execute(
        "SELECT * FROM lectures WHERE user_id=%s ORDER BY created_at DESC",
        (user_id,)
    )
    lectures = cursor.fetchall()   # ✅ match template variable

    return render_template("studio/dashboard.html", lectures=lectures)  # ✅ not 'videos'


# -------- STUDIO: EDIT VIDEO --------
@app.route("/studio/edit/<int:video_id>", methods=["GET", "POST"])
def studio_edit_video(video_id):
    # Fetch the video for the current user
    cursor.execute(
        "SELECT * FROM lectures WHERE id=%s AND user_id=%s",
        (video_id, session["user_id"])
    )
    video = cursor.fetchone()
    if not video:
        flash("Video not found.", "danger")
        return redirect(url_for("studio_dashboard"))

    if request.method == "POST":
        title = request.form["title"]
        description = request.form["description"]

        # Handle thumbnail upload
        thumb_file = request.files.get("thumbnail")
        if thumb_file and thumb_file.filename != "":
            import os, secrets

            # Generate unique filename and save
            ext = os.path.splitext(thumb_file.filename)[1]
            filename = f"thumb_{session['user_id']}_{secrets.token_hex(8)}{ext}"
            upload_path = os.path.join(app.root_path, "static/uploads/videos", filename)
            os.makedirs(os.path.dirname(upload_path), exist_ok=True)
            thumb_file.save(upload_path)

            # Store relative path in DB
            thumbnail_rel_path = f"uploads/videos/{filename}"

            # Update title, description, and thumbnail
            cursor.execute(
                "UPDATE lectures SET title=%s, description=%s, thumbnail=%s WHERE id=%s",
                (title, description, thumbnail_rel_path, video_id)
            )
        else:
            # Update only title and description
            cursor.execute(
                "UPDATE lectures SET title=%s, description=%s WHERE id=%s",
                (title, description, video_id)
            )

        conn.commit()
        flash("Video updated successfully!", "success")
        return redirect(url_for("studio_dashboard"))

    return render_template("studio/edit_video.html", video=video)


# -------- STUDIO: SHARE LINK --------
@app.route("/studio/share/<int:video_id>")
def studio_share_video(video_id):
    share_url = url_for("watch_video", video_id=video_id, _external=True)
    return jsonify({"share_url": share_url})


@app.route("/watch/<int:video_id>")
def watch_video(video_id):
    # Get video + uploader info
    cursor.execute("""
        SELECT l.*, u.name as user_name, u.profile_pic as user_pic, u.created_at as user_joined
        FROM lectures l
        JOIN users u ON l.user_id = u.id
        WHERE l.id = %s
    """, (video_id,))
    video = cursor.fetchone()

    if not video:
        flash("Video not found.", "danger")
        return redirect(url_for("homepage"))

    # ✅ Fix hls_master path
    if video["hls_master"]:
        video["hls_master"] = video["hls_master"].replace("\\", "/")
        if video["hls_master"].count("uploads/videos/") > 1:
            idx = video["hls_master"].rfind("uploads/videos/")
            video["hls_master"] = video["hls_master"][idx:]

    # ✅ Track unique views
    ip_address = request.remote_addr
    cursor.execute("""
        SELECT * FROM video_views
        WHERE video_id=%s AND ip_address=%s AND viewed_at >= NOW() - INTERVAL 30 MINUTE
    """, (video_id, ip_address))
    if not cursor.fetchone():
        cursor.execute("INSERT INTO video_views (video_id, ip_address) VALUES (%s, %s)", (video_id, ip_address))
        conn.commit()

    # ✅ Counts
    cursor.execute("SELECT COUNT(*) as views FROM video_views WHERE video_id=%s", (video_id,))
    views = cursor.fetchone()["views"]
    cursor.execute("SELECT COUNT(*) as likes FROM video_likes WHERE video_id=%s AND reaction='like'", (video_id,))
    likes = cursor.fetchone()["likes"]
    cursor.execute("SELECT COUNT(*) as dislikes FROM video_likes WHERE video_id=%s AND reaction='dislike'", (video_id,))
    dislikes = cursor.fetchone()["dislikes"]

    # ✅ Comments
    cursor.execute("""
        SELECT vc.*, u.name, u.profile_pic
        FROM video_comments vc
        JOIN users u ON vc.user_id = u.id
        WHERE vc.video_id=%s
        ORDER BY vc.created_at DESC
    """, (video_id,))
    comments = cursor.fetchall()

    # ✅ Block 1: More from same uploader
    cursor.execute("""
        SELECT l.*, 
               u.name AS user_name, 
               u.profile_pic AS user_pic,
               (SELECT COUNT(*) FROM video_views v WHERE v.video_id = l.id) as views
        FROM lectures l
        JOIN users u ON l.user_id = u.id
        WHERE l.user_id = %s AND l.id != %s
        ORDER BY l.created_at DESC
        LIMIT 6
    """, (video["user_id"], video_id))
    same_uploader_videos = cursor.fetchall()

    # ✅ Block 2: Most relevant / popular
    cursor.execute("""
        SELECT l.*, 
               u.name AS user_name, 
               u.profile_pic AS user_pic,
               (SELECT COUNT(*) FROM video_views v WHERE v.video_id = l.id) as views,
               (SELECT COUNT(*) FROM video_likes vl WHERE vl.video_id = l.id AND vl.reaction='like') as likes
        FROM lectures l
        JOIN users u ON l.user_id = u.id
        WHERE l.id != %s
        ORDER BY likes DESC, views DESC
        LIMIT 6
    """, (video_id,))
    popular_videos = cursor.fetchall()

    return render_template("studio/watch.html",
                           video=video,
                           views=views,
                           likes=likes,
                           dislikes=dislikes,
                           comments=comments,
                           same_uploader_videos=same_uploader_videos,
                           popular_videos=popular_videos)



# ---------- ADD COMMENT ----------
@app.route("/video/<int:video_id>/comment", methods=["POST"])
def video_comment(video_id):
    if "user_id" not in session:
        flash("Login required to comment.", "danger")
        return redirect(url_for("login"))

    comment = request.form.get("comment", "").strip()
    if not comment:
        flash("Comment cannot be empty.", "warning")
        return redirect(url_for("watch_video", video_id=video_id))

    cursor.execute("INSERT INTO video_comments (user_id, video_id, comment) VALUES (%s, %s, %s)",
                   (session["user_id"], video_id, comment))
    conn.commit()
    return redirect(url_for("watch_video", video_id=video_id))


# -------- STUDIO: VIDEO ANALYTICS --------
@app.route("/studio/analytics/<int:video_id>")
def studio_video_analytics(video_id):
    cursor.execute("SELECT * FROM lectures WHERE id=%s AND user_id=%s",
                   (video_id, session["user_id"]))
    video = cursor.fetchone()
    if not video:
        flash("Video not found.", "danger")
        return redirect(url_for("studio_dashboard"))

    # --- Total counts ---
    cursor.execute("SELECT COUNT(*) as views FROM video_views WHERE video_id=%s", (video_id,))
    views = cursor.fetchone()["views"]

    cursor.execute("SELECT COUNT(*) as likes FROM video_likes WHERE video_id=%s AND reaction='like'", (video_id,))
    likes = cursor.fetchone()["likes"]

    cursor.execute("SELECT COUNT(*) as comments FROM video_comments WHERE video_id=%s", (video_id,))
    comments = cursor.fetchone()["comments"]

    # --- Views trend ---
    cursor.execute("""
        SELECT DATE(created_at) as date, COUNT(*) as count
        FROM video_views
        WHERE video_id=%s
        GROUP BY DATE(created_at)
        ORDER BY date
    """, (video_id,))
    view_rows = cursor.fetchall()
    dates = [r["date"].strftime("%b %d") for r in view_rows]
    views_over_time = [r["count"] for r in view_rows]

    # --- Likes trend ---
    cursor.execute("""
        SELECT DATE(created_at) as date, COUNT(*) as count
        FROM video_likes
        WHERE video_id=%s AND reaction='like'
        GROUP BY DATE(created_at)
        ORDER BY date
    """, (video_id,))
    like_rows = cursor.fetchall()
    likes_over_time = [r["count"] for r in like_rows]

    # --- Comments trend ---
    cursor.execute("""
        SELECT DATE(created_at) as date, COUNT(*) as count
        FROM video_comments
        WHERE video_id=%s
        GROUP BY DATE(created_at)
        ORDER BY date
    """, (video_id,))
    comment_rows = cursor.fetchall()
    comments_over_time = [r["count"] for r in comment_rows]

    analytics = {
        "views": views,
        "likes": likes,
        "comments": comments,
        "dates": dates,
        "views_over_time": views_over_time,
        "likes_over_time": likes_over_time,
        "comments_over_time": comments_over_time
    }

    return render_template("studio/analytics.html",
                           video=video,
                           analytics=analytics)


@app.route("/studio/delete/<int:video_id>", methods=["POST"])
def studio_delete_video(video_id):
    if "user_id" not in session:
        return redirect(url_for("login"))

    cursor.execute("SELECT * FROM lectures WHERE id=%s AND user_id=%s", (video_id, session["user_id"]))
    video = cursor.fetchone()

    if not video:
        flash("Video not found or unauthorized.", "danger")
        return redirect(url_for("studio_dashboard"))

    try:
        # ✅ Delete MP4 fallback files
        for path in [video["video_path"], video["video_480p"], video["video_720p"], video["video_1080p"]]:
            if path:
                abs_path = os.path.join(app.config["VIDEO_UPLOAD_FOLDER"], path)
                if os.path.exists(abs_path):
                    os.remove(abs_path)
                    print(f"Deleted file: {abs_path}")

        # ✅ Delete HLS folder
        if video["hls_master"]:
            # Convert relative "uploads/videos/..." → absolute path
            hls_dir = os.path.dirname(os.path.join(app.static_folder, video["hls_master"]))
            if os.path.exists(hls_dir):
                shutil.rmtree(hls_dir, ignore_errors=True)
                print(f"Deleted HLS folder: {hls_dir}")

        # ✅ Delete DB record
        cursor.execute("DELETE FROM lectures WHERE id=%s", (video_id,))
        conn.commit()
        flash("Video deleted successfully!", "success")

    except Exception as e:
        print("❌ Delete error:", e)
        flash("Error deleting video files.", "danger")

    return redirect(url_for("studio_dashboard"))


# ✅ Utility function to generate random session key
def generate_session_key(length=6):
    return ''.join(random.choices(string.ascii_letters + string.digits, k=length))


# ✅ Go Live route with multi-quality HLS support
@app.route("/go_live", methods=["GET", "POST"])
def go_live():
    if "user_id" not in session:
        flash("Please log in to start a live stream.")
        return redirect(url_for("login"))

    user_id = session["user_id"]

    # ✅ Check if user already has an active stream
    cursor.execute("""
        SELECT id, title, description, thumbnail, rtmp_url, stream_key
        FROM live_streams
        WHERE user_id=%s AND status='live'
        ORDER BY created_at DESC
        LIMIT 1
    """, (user_id,))
    active_stream = cursor.fetchone()

    if active_stream:
        # Redirect directly to credentials page of existing stream
        return render_template(
            "live_credentials.html",
            rtmp_url=active_stream["rtmp_url"],
            stream_key=active_stream["stream_key"],
            stream_id=active_stream["id"],
            thumbnail=active_stream["thumbnail"],
            title=active_stream["title"],
            description=active_stream["description"]
        )

    # ✅ No active stream → normal flow
    if request.method == "POST":
        title = request.form["title"]
        description = request.form.get("description", "")
        thumbnail = request.files.get("thumbnail")

        # Save thumbnail if uploaded
        thumbnail_path = None
        if thumbnail:
            filename = f"live_{user_id}_{int(datetime.now().timestamp())}.jpg"
            filepath = f"static/uploads/live/thumbnail/{filename}"
            os.makedirs(os.path.dirname(filepath), exist_ok=True)
            thumbnail.save(filepath)
            thumbnail_path = f"uploads/live/thumbnail/{filename}"

        # Generate session-based stream key
        session_key = generate_session_key()
        rtmp_url = "rtmp://localhost/live"

        # Insert into DB
        cursor.execute("""
            INSERT INTO live_streams 
            (user_id, title, description, thumbnail, rtmp_url, stream_key, status, created_at) 
            VALUES (%s,%s,%s,%s,%s,%s,'live',NOW())
        """, (user_id, title, description, thumbnail_path, rtmp_url, session_key))
        conn.commit()
        stream_id = cursor.lastrowid

        # ✅ Create HLS folder
        hls_path = f"/usr/local/nginx/html/hls/{session_key}"
        os.makedirs(hls_path, exist_ok=True)

        # Optional: fix permissions for Nginx
        subprocess.run(["sudo", "chown", "-R", "nobody:nogroup", hls_path])

        # ✅ Generate master playlist for multi-quality HLS
        master_playlist = f"""
#EXTM3U
#EXT-X-VERSION:3
#EXT-X-STREAM-INF:BANDWIDTH=800000,RESOLUTION=854x480
480p.m3u8
#EXT-X-STREAM-INF:BANDWIDTH=1500000,RESOLUTION=1280x720
720p.m3u8
#EXT-X-STREAM-INF:BANDWIDTH=3000000,RESOLUTION=1920x1080
1080p.m3u8
"""
        with open(f"{hls_path}/index.m3u8", "w") as f:
            f.write(master_playlist)

        # ✅ Generate FFmpeg command for multi-quality (copy/paste in WSL)
        ffmpeg_cmd = f"""
ffmpeg -i <your-webcam-or-rtmp-input> \\
  -filter_complex "[0:v]split=3[v480][v720][v1080]; \
[v480]scale=w=854:h=480[v480out]; \
[v720]scale=w=1280:h=720[v720out]; \
[v1080]scale=w=1920:h=1080[v1080out]" \\
  -map "[v480out]" -c:v:0 libx264 -b:v:0 800k -g 48 -c:a aac -b:a 96k -f hls -hls_time 4 -hls_list_size 5 -hls_flags independent_segments -hls_segment_filename "{hls_path}/480p_%03d.ts" "{hls_path}/480p.m3u8" \\
  -map "[v720out]" -c:v:1 libx264 -b:v:1 1500k -g 48 -c:a aac -b:a 128k -f hls -hls_time 4 -hls_list_size 5 -hls_flags independent_segments -hls_segment_filename "{hls_path}/720p_%03d.ts" "{hls_path}/720p.m3u8" \\
  -map "[v1080out]" -c:v:2 libx264 -b:v:2 3000k -g 48 -c:a aac -b:a 192k -f hls -hls_time 4 -hls_list_size 5 -hls_flags independent_segments -hls_segment_filename "{hls_path}/1080p_%03d.ts" "{hls_path}/1080p.m3u8"
"""

        # ✅ Render credentials page
        return render_template("live_credentials.html",
                               rtmp_url=rtmp_url,
                               stream_key=session_key,
                               stream_id=stream_id,
                               thumbnail=thumbnail_path,
                               title=title,
                               description=description,
                               ffmpeg_cmd=ffmpeg_cmd)

    return render_template("go_live.html")



@app.route("/live/<int:stream_id>/stats")
def live_stats(stream_id):
    # viewers in the last 30s are considered active
    cursor.execute("""
        SELECT COUNT(DISTINCT user_id) AS viewers
        FROM live_viewers
        WHERE stream_id=%s AND last_seen > (NOW() - INTERVAL 30 SECOND)
    """, (stream_id,))
    viewers = cursor.fetchone()["viewers"]

    # likes
    cursor.execute("""
        SELECT SUM(reaction='like') AS likes
        FROM live_likes
        WHERE stream_id=%s
    """, (stream_id,))
    likes = cursor.fetchone()["likes"]

    return jsonify({
        "viewers": viewers or 0,
        "likes": likes or 0
    })


@app.route("/end_stream/<int:stream_id>", methods=["POST"])
def end_stream(stream_id):
    if "user_id" not in session:
        flash("Please log in to end a stream.")
        return redirect(url_for("login"))

    # Ensure the stream belongs to this user
    cursor.execute("SELECT user_id FROM live_streams WHERE id=%s", (stream_id,))
    result = cursor.fetchone()
    if not result or result["user_id"] != session["user_id"]:
        flash("Unauthorized action.")
        return redirect(url_for("studio_dashboard"))

    # Mark as ended
    cursor.execute("UPDATE live_streams SET status='ended' WHERE id=%s", (stream_id,))
    conn.commit()

    flash("Stream ended successfully.")
    return redirect(url_for("studio_dashboard"))



# Show all currently live streams
@app.route("/live")
def live_streams_list():
    cursor.execute("""
        SELECT ls.*, u.name as user_name, u.profile_pic
        FROM live_streams ls
        JOIN users u ON ls.user_id = u.id
        WHERE ls.status='live'
        ORDER BY ls.created_at DESC
    """)
    live_streams = cursor.fetchall()
    return render_template("live_list.html", live_streams=live_streams)

# Watch a live stream
@app.route("/live/<int:stream_id>")
def watch_live(stream_id):
    # Get stream info
    cursor.execute("""
        SELECT ls.*, u.name AS user_name, u.profile_pic, u.created_at AS user_joined
        FROM live_streams ls
        JOIN users u ON ls.user_id = u.id
        WHERE ls.id=%s AND ls.status='live'
    """, (stream_id,))
    stream = cursor.fetchone()

    if not stream:
        flash("This stream is not available.", "danger")
        return redirect(url_for("live_streams_list"))

    # HLS URL served by Nginx
    base_url = request.host_url.rstrip("/")
    hls_url = f"{base_url}/hls/{stream['stream_key']}/index.m3u8"


    # Like/Dislike counts
    cursor.execute("""
        SELECT 
            SUM(reaction='like') AS likes,
            SUM(reaction='dislike') AS dislikes
        FROM live_likes
        WHERE stream_id=%s
    """, (stream_id,))
    reactions = cursor.fetchone()

    like_count = reactions["likes"] or 0
    dislike_count = reactions["dislikes"] or 0
 # track viewer
    if "user_id" in session:
        user_id = session["user_id"]
        cursor.execute("""
            INSERT INTO live_viewers (stream_id, user_id, last_seen)
            VALUES (%s, %s, NOW())
            ON DUPLICATE KEY UPDATE last_seen=NOW()
        """, (stream_id, user_id))
        conn.commit()
    # Comments
    cursor.execute("""
        SELECT lc.*, u.name, u.profile_pic
        FROM live_comments lc
        JOIN users u ON lc.user_id = u.id
        WHERE lc.stream_id=%s
        ORDER BY lc.created_at DESC
    """, (stream_id,))
    comments = cursor.fetchall()

    return render_template("watch_live.html",
                           stream=stream,
                           hls_url=hls_url,
                           like_count=like_count,
                           dislike_count=dislike_count,
                           comments=comments)

@app.route('/hls/<path:path>')
def proxy_hls(path):
    """Proxy HLS files from Nginx (port 8080) to Flask (port 5000)."""
    nginx_url = f"http://172.24.248.205:8080/hls/{path}"   # Nginx HLS source

    try:
        r = requests.get(nginx_url, stream=True, timeout=5)
        excluded_headers = [
            'content-encoding', 'content-length',
            'transfer-encoding', 'connection'
        ]
        headers = [(name, value) for (name, value) in r.raw.headers.items()
                   if name.lower() not in excluded_headers]
        return Response(r.iter_content(chunk_size=1024),
                        headers=headers,
                        status=r.status_code)
    except Exception as e:
        return f"Error proxying HLS: {e}", 500

from flask import jsonify, request

@app.route("/live/<int:stream_id>/react", methods=["POST"])
def live_react(stream_id):
    user_id = session.get("user_id")
    if not user_id:
        return jsonify({"status": "error", "message": "Login required"}), 401

    data = request.get_json()
    reaction = data.get("reaction")

    if reaction not in ["like", "dislike"]:
        return jsonify({"status": "error", "message": "Invalid reaction"}), 400

    # Insert or update reaction
    cursor.execute("""
        INSERT INTO live_likes (stream_id, user_id, reaction)
        VALUES (%s, %s, %s)
        ON DUPLICATE KEY UPDATE reaction=%s
    """, (stream_id, user_id, reaction, reaction))
    conn.commit()

    # Updated counts
    cursor.execute("""
        SELECT 
            SUM(reaction='like') AS likes,
            SUM(reaction='dislike') AS dislikes
        FROM live_likes
        WHERE stream_id=%s
    """, (stream_id,))
    reactions = cursor.fetchone()

    return jsonify({
        "status": "success",
        "likes": reactions["likes"] or 0,
        "dislikes": reactions["dislikes"] or 0,
        "user_reaction": reaction
    })


@app.route("/live/<int:stream_id>/comment", methods=["POST"])
def live_comment(stream_id):
    user_id = session.get("user_id")
    comment = request.form["comment"]

    cursor.execute("""
        INSERT INTO live_comments (stream_id, user_id, comment)
        VALUES (%s, %s, %s)
    """, (stream_id, user_id, comment))
    conn.commit()

    return redirect(url_for("watch_live", stream_id=stream_id))


# ---------------- UPLOAD NOTES ----------------
NOTES_UPLOAD_FOLDER = "static/uploads/notes"
os.makedirs(NOTES_UPLOAD_FOLDER, exist_ok=True)
app.config["NOTES_UPLOAD_FOLDER"] = NOTES_UPLOAD_FOLDER

@app.route("/upload_notes", methods=["GET", "POST"])
def upload_notes():
    if "user_id" not in session:
        return redirect(url_for("login"))

    if request.method == "GET":
        return render_template("upload_notes.html")

    file = request.files.get("note")
    title = request.form.get("title")
    description = request.form.get("description")
    price = request.form.get("price", 0)  # new field

    # Validate inputs
    if not file or file.filename == "":
        return jsonify({"status": "error", "message": "No file uploaded"}), 400

    # ✅ Validate price (developer restriction: only 20–30 allowed)
    try:
        price = int(price)
        if price < 20 or price > 30:
            return jsonify({"status": "error", "message": "Price must be between 20 and 30 coins"}), 400
    except ValueError:
        return jsonify({"status": "error", "message": "Invalid price format"}), 400

    # Allowed extensions for notes
    allowed_ext = {"pdf", "doc", "docx", "ppt", "pptx", "txt", "jpg", "jpeg", "png"}
    ext = file.filename.rsplit(".", 1)[-1].lower()

    if ext not in allowed_ext:
        return jsonify({"status": "error", "message": "Invalid file format"}), 400

    try:
        filename = secure_filename(file.filename)
        filepath = os.path.join(app.config["NOTES_UPLOAD_FOLDER"], filename)
        file.save(filepath)

        relative_path = f"uploads/notes/{filename}"

        # ✅ Insert with price
        cursor.execute("""
            INSERT INTO notes (user_id, title, description, filename, filepath, price, uploaded_at)
            VALUES (%s, %s, %s, %s, %s, %s, NOW())
        """, (session["user_id"], title, description, filename, relative_path, price))
        conn.commit()

        return jsonify({
            "status": "success",
            "message": f"Note uploaded successfully! (Price: {price} coins)",
            "filename": filename
        })

    except Exception as e:
        print("❌ Upload Notes Error:", e)
        return jsonify({"status": "error", "message": "Server error"}), 500



# ---------------- STORE (All Notes) ----------------
@app.route("/store")
def store():
    if "user_id" not in session:
        return redirect(url_for("login"))

    cursor.execute("""
        SELECT n.id, n.filename, n.filepath, n.description, n.uploaded_at, 
               n.price, n.user_id AS uploader_id,
               u.name AS user_name, u.profile_pic
        FROM notes n
        JOIN users u ON n.user_id = u.id
        ORDER BY n.uploaded_at DESC
    """)
    all_notes = cursor.fetchall()

    return render_template("store.html", all_notes=all_notes)

@app.route("/purchase/<int:note_id>", methods=["POST"])
def purchase(note_id):
    if "user_id" not in session:
        return jsonify({"status": "error", "msg": "Please login first"}), 403

    buyer_id = session["user_id"]

    cursor.execute("SELECT user_id AS uploader_id, filename, filepath, price, title FROM notes WHERE id = %s", (note_id,))
    note = cursor.fetchone()
    if not note:
        return jsonify({"status": "error", "msg": "Note not found"}), 404

    price = float(note["price"])
    uploader_id = note["uploader_id"]

    # Fetch buyer wallet
    cursor.execute("SELECT balance FROM wallet WHERE user_id = %s", (buyer_id,))
    wallet = cursor.fetchone()
    if not wallet or wallet["balance"] < price:
        return jsonify({"status": "error", "msg": "Insufficient wallet balance"}), 400

    # Deduct from buyer
    cursor.execute("UPDATE wallet SET balance = balance - %s WHERE user_id = %s", (price, buyer_id))
    cursor.execute("INSERT INTO transactions (user_id, type, amount, time) VALUES (%s, %s, %s, NOW())",
                   (buyer_id, f"Purchased: {note['filename']}", -price))

    # Add 60% to uploader
    tutor_share = round(price * 0.6, 2)
    cursor.execute("UPDATE wallet SET balance = balance + %s WHERE user_id = %s", (tutor_share, uploader_id))
    cursor.execute("INSERT INTO transactions (user_id, type, amount, time) VALUES (%s, %s, %s, NOW())",
                   (uploader_id, f"Sold: {note['filename']}", tutor_share))

    # Record purchase
    cursor.execute("INSERT INTO purchases (user_id, note_id) VALUES (%s, %s)", (buyer_id, note_id))

    conn.commit()

    return jsonify({
        "status": "success",
        "msg": f"Purchased successfully for {price} coins!",
        "download_url": url_for('download_note', note_id=note_id)
    })

@app.route("/download/<int:note_id>")
def download_note(note_id):
    if "user_id" not in session:
        return redirect(url_for("login"))

    # Check if user purchased or is uploader
    cursor.execute("SELECT user_id, filename, filepath FROM notes WHERE id = %s", (note_id,))
    note = cursor.fetchone()

    if not note:
        abort(404)

    # Only uploader or buyer can download
    if note["user_id"] != session["user_id"]:
        cursor.execute("SELECT * FROM purchases WHERE user_id = %s AND note_id = %s",
                       (session["user_id"], note_id))
        if not cursor.fetchone():
            flash("Please purchase this note before downloading.", "error")
            return redirect(url_for("store"))

    return send_from_directory(
        directory=app.config["NOTES_UPLOAD_FOLDER"],
        path=note["filename"],
        as_attachment=True
    )


@app.route("/studio/notes/edit/<int:note_id>", methods=["GET", "POST"])
def edit_note(note_id):
    if "user_id" not in session:
        return redirect(url_for("login"))

    # Fetch note info from database
    cursor.execute(
        "SELECT * FROM notes WHERE id=%s AND user_id=%s",
        (note_id, session["user_id"])
    )
    note = cursor.fetchone()
    if not note:
        return redirect(url_for("studio_dashboard"))

    if request.method == "POST":
        new_title = request.form.get("title")
        new_description = request.form.get("description")

        cursor.execute("""
            UPDATE notes
            SET title=%s, description=%s
            WHERE id=%s
        """, (new_title, new_description, note_id))
        conn.commit()

        return redirect(url_for("studio_dashboard"))

    # Render edit page
    return render_template("studio/edit_note.html", note=note)



@app.route("/studio/notes/delete/<int:note_id>", methods=["POST"])
def delete_note(note_id):
    if "user_id" not in session:
        return redirect(url_for("login"))

    # Fetch note info from database
    cursor.execute(
        "SELECT filename, filepath FROM notes WHERE id=%s AND user_id=%s",
        (note_id, session["user_id"])
    )
    note = cursor.fetchone()

    if note:
        # Delete file from static folder
        file_path = os.path.join(app.static_folder, note["filepath"])
        if os.path.exists(file_path):
            os.remove(file_path)

        # Delete record from database
        cursor.execute("DELETE FROM notes WHERE id=%s", (note_id,))
        conn.commit()

    return redirect(url_for("studio_dashboard"))


@app.route("/games")
def games():
    if "user_id" not in session: 
        return redirect(url_for("login"))
    diff = request.args.get("difficulty")
    if diff:
        cursor.execute("""
            SELECT DISTINCT video_id, difficulty 
            FROM quiz_questions 
            WHERE LOWER(difficulty) = LOWER(%s)
        """, (diff,))
    else:
        cursor.execute("""
            SELECT DISTINCT video_id, difficulty 
            FROM quiz_questions
        """)

    rows = cursor.fetchall()

    # join video titles
    for r in rows:
        cursor.execute("SELECT title FROM lectures WHERE id=%s", (r["video_id"],))
        lec = cursor.fetchone()
        r["title"] = lec["title"] if lec else f"Video {r['video_id']}"
    print("🎮 Games loaded:", len(rows), "records")

    return render_template("games.html", rows=rows, diff=diff)


@app.route("/quiz/<int:video_id>")
def quiz_page(video_id):
    uid = session.get("user_id")

    cursor.execute("SELECT * FROM quiz_results WHERE user_id=%s AND video_id=%s ORDER BY created_at DESC LIMIT 1", (uid, video_id))
    prev = cursor.fetchone()

    cursor.execute("SELECT * FROM lectures WHERE id=%s", (video_id,))
    lecture = cursor.fetchone()

    diff = request.args.get("difficulty", "Easy")

    if prev and request.args.get("reattempt") != "1":
        cursor.execute("""
            SELECT qr.*, u.name FROM quiz_results qr 
            JOIN users u ON qr.user_id=u.id
            WHERE video_id=%s ORDER BY score DESC, time_taken ASC LIMIT 10
        """, (video_id,))
        leaderboard = cursor.fetchall()
        return render_template("quiz_result.html", lecture=lecture, result=prev, leaderboard=leaderboard, can_reattempt=True)

    # Otherwise, load quiz again (reattempt)
    cursor.execute("""
        SELECT id, question, opt_a, opt_b, opt_c, opt_d 
        FROM quiz_questions
        WHERE video_id=%s AND difficulty=%s 
        ORDER BY RAND() LIMIT 15
    """, (video_id, diff))
    qs = cursor.fetchall()

    return render_template("quiz_take.html", lecture=lecture, questions=qs, difficulty=diff)


@app.route("/submit_quiz", methods=["POST"])
def submit_quiz():
    if "user_id" not in session:
        return jsonify({"status": "error", "msg": "Login required"}), 403

    uid = session["user_id"]
    data = request.json
    vid = data["video_id"]
    ans = data["answers"]
    total = data["total_time"]

    # ---- Check if user attempted this video before ----
    cursor.execute("SELECT COUNT(*) AS attempts FROM quiz_attempts WHERE user_id=%s AND video_id=%s", (uid, vid))
    attempts = cursor.fetchone()["attempts"]

    # ---- If more than 0, deduct 20 coins ----
    if attempts > 0:
        cursor.execute("SELECT balance FROM wallet WHERE user_id=%s", (uid,))
        wallet = cursor.fetchone()
        if not wallet or wallet["balance"] < 20:
            return jsonify({"status": "error", "msg": "Insufficient wallet balance to reattempt quiz."}), 400

        cursor.execute("UPDATE wallet SET balance = balance - 20 WHERE user_id=%s", (uid,))
        cursor.execute("INSERT INTO transactions (user_id, type, amount, time) VALUES (%s, %s, %s, NOW())",
                       (uid, f"Quiz Reattempt - Video {vid}", -20))
        conn.commit()

    # ---- Evaluate Quiz ----
    corrects = 0
    for a in ans:
        cursor.execute("SELECT correct FROM quiz_questions WHERE id=%s", (a["q_id"],))
        row = cursor.fetchone()
        if row and row["correct"] == a["ans"]:
            corrects += 1

    score = corrects
    acc = round(corrects / len(ans) * 100, 2)

    # ---- Save result ----
    cursor.execute("""
        INSERT INTO quiz_results(user_id, video_id, score, accuracy, time_taken)
        VALUES(%s,%s,%s,%s,%s)
    """, (uid, vid, score, acc, total))
    conn.commit()

    # ---- Record attempt ----
    cursor.execute("INSERT INTO quiz_attempts (user_id, video_id, score, accuracy) VALUES (%s,%s,%s,%s)",
                   (uid, vid, score, acc))
    conn.commit()

    # ---- Reward if accuracy ≥ 80% ----
    if acc >= 80:
        cursor.execute("UPDATE wallet SET balance = balance + 30 WHERE user_id=%s", (uid,))
        cursor.execute("INSERT INTO transactions (user_id, type, amount, time) VALUES (%s, %s, %s, NOW())",
                       (uid, f"Quiz Reward - Video {vid}", 30))
        conn.commit()

    return jsonify({
        "status": "success",
        "score": score,
        "accuracy": acc,
        "msg": f"Quiz submitted! {'You earned +30 coins 🎉' if acc >= 80 else ''}"
    })


@app.route("/check_quiz/<int:video_id>")
def check_quiz(video_id):
    db = mysql.connector.connect(
        host="localhost", user="root", password="", port=3307, database="vidya vahini"
    )
    cur = db.cursor(dictionary=True)
    cur.execute("SELECT * FROM quiz_questions WHERE video_id=%s", (video_id,))
    data = cur.fetchall()
    cur.close()
    db.close()

    if not data:
        return f"<h3>No questions found for video {video_id}</h3>"

    html = f"<h3>Found {len(data)} questions for video {video_id}</h3><ul>"
    for q in data:
        html += f"<li>{q['question']}<br><b>A:</b> {q['opt_a']} | <b>B:</b> {q['opt_b']} | <b>C:</b> {q['opt_c']} | <b>D:</b> {q['opt_d']}</li><hr>"
    html += "</ul>"
    return html

# ------------------ WALLET PAGE ------------------
@app.route('/wallet')
def wallet():
    if 'user_id' not in session:
        flash("Please login to access your wallet.", "error")
        return redirect(url_for('login'))

    user_id = session['user_id']

    # Create wallet if not exists
    cursor.execute("SELECT * FROM wallet WHERE user_id = %s", (user_id,))
    wallet = cursor.fetchone()
    if not wallet:
        cursor.execute("INSERT INTO wallet (user_id, balance) VALUES (%s, %s)", (user_id, 0))
        conn.commit()
        wallet = {'balance': 0}

    # Fetch last 20 transactions
    cursor.execute("SELECT * FROM transactions WHERE user_id = %s ORDER BY time DESC LIMIT 20", (user_id,))
    transactions = cursor.fetchall()

    # Convert values
    for t in transactions:
        if isinstance(t['amount'], Decimal):
            t['amount'] = float(t['amount'])
        if isinstance(t['time'], datetime):
            t['time'] = t['time'].strftime("%b %d, %Y %I:%M %p")

    return render_template('wallet.html', wallet=wallet, transactions=transactions)

# ------------------ WALLET TOP-UP ------------------
@app.route('/wallet/topup', methods=['POST'])
def wallet_topup():
    if 'user_id' not in session:
        flash("Please login to access your wallet.", "error")
        return redirect(url_for('login'))

    user_id = session['user_id']
    amount = request.form.get('amount')

    if not amount or float(amount) <= 0:
        flash("Enter a valid top-up amount.", "error")
        return redirect(url_for('wallet'))

    amount = float(amount)

    # Update wallet balance
    cursor.execute("UPDATE wallet SET balance = balance + %s WHERE user_id = %s", (amount, user_id))
    cursor.execute(
        "INSERT INTO transactions (user_id, type, amount, time) VALUES (%s, %s, %s, NOW())",
        (user_id, 'Top-up (Card)', amount)
    )
    conn.commit()

    flash(f"Successfully added {amount} Coins to your wallet!", "success")
    return redirect(url_for('wallet'))
if __name__ == "__main__":
    app.run(host='0.0.0.0', port=5000, debug=False)
