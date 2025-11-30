# reddit_to_csv_for_R.py
# 2025 — saves perfect CSV for R text mining

import requests
import csv
import json
from datetime import datetime

# Paste ANY normal Reddit thread URL here
url = "https://www.reddit.com/r/GetEmployed/comments/1jgkls5/how_the_hell_do_you_actually_get_a_job_in_2025/.json"

headers = {"User-Agent": "reddit-textmining-bot/1.0 (for R analysis)"}

print("Downloading comments...")
response = requests.get(url, headers=headers)
data = response.json()

comments = []

for item in data[1]["data"]["children"]:
    if item["kind"] != "t1":  # skip "more comments" placeholders
        continue
    c = item["data"]

    # Clean the text a bit (remove newlines, extra spaces)
    body = c.get("body", "")
    body = body.replace("\n", " ").replace("\r", " ").strip()
    # if len(body) < 20:  # skip very short comments (optional)
    #     continue

    comments.append({
        "comment_id": c.get("id", ""),
        "author": c.get("author", "[deleted]"),
        "created_utc": datetime.utcfromtimestamp(c.get("created_utc", 0)).strftime('%Y-%m-%d %H:%M:%S'),
        "score": c.get("score", 0),
        "ups": c.get("ups", 0),
        "downs": c.get("downs", 0),
        "text": body,
        "parent_id": c.get("parent_id", ""),
        "link_id": c.get("link_id", ""),
        "subreddit": c.get("subreddit", ""),
        "controversiality": c.get("controversiality", 0),
        "gilded": c.get("gilded", 0)
    })

print(f"Found {len(comments)} usable comments")

# Save as CSV — perfect format for R
csv_filename = "reddit_comments_for_R.csv"

with open(csv_filename, "w", newline="", encoding="utf-8") as f:
    writer = csv.DictWriter(f, fieldnames=comments[0].keys())
    writer.writeheader()
    writer.writerows(comments)

print(f"Saved to {csv_filename}")
print("Ready for R! Use: read_csv('reddit_comments_for_R.csv')")