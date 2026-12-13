> Historical README retained from before the folder cleanup. Paths and release statements below describe the earlier layout. Use the repository README and `docs/release/GOOGLE_PLAY.md` for current instructions.

> Production privacy update (December 12, 2026): the root Flutter app now requires an explicitly configured verified HTTPS backend. A replacement server is in `backend/`; read its README before deployment. Do not publish the previously signed 1.0.1 (7) bundle as containing these changes. The next candidate is 1.0.2 (8). Original-backend data handling, public operator/contact details, moderation staffing, live checks and device QA still need completion.

> Android release source: use the Flutter project at this repository root. The `app/` folder is a legacy copy and must not be used to build a release. See `scripts/build_release.sh`. Restore the existing Play upload keystore locally in `android/key.properties`; never commit signing credentials.

<!-- PROJECT TITLE -->
<div>
  <h1 style="bold">
    Saathi - A Modern Approach to Mental Wellness
  </h1>

  <br>

![Image](images/vayu1.png)

  <hr>
</div>

<h2>About This Project</h2>
Saathi wellbeing companion offers a holistic approach to mental wellness through an intuitive and accessible digital platform. Our solution addresses common mental health challenges including depression, anxiety, and stress by providing diverse therapeutic tools and resources. Through a streamlined authentication process, users gain access to features like personal journaling, guided meditation sessions, and breathing techniques. The platform includes an anonymous community space where individuals can connect, share their journeys, and find mutual support. We've built this to be a safe haven where mental health can be nurtured and managed through personalized, convenient tools.

<h2>Optional AI Wellbeing Conversations</h2>

![Image](WhatsApp Image 2025-11-15 at 03.42.27.jpeg)

<br>
<br>
<h2>Our Solution Approach</h2>

We've integrated critical mental wellness resources into a unified, seamless experience. Upon authentication, users identify their specific mental health concerns—whether it's depression, stress, or anxiety—and receive customized tools tailored to their needs. The platform encompasses various capabilities including emotional tracking, mindfulness meditation, personal reflection journals, and calming breath work exercises that empower self-directed mental health management.

Beyond self-care tools, we've incorporated a Cognitive Behavioral Therapy (CBT) assessment to help users evaluate their mental state. The platform also reserves a place for future professional support; booking is currently unavailable and hosts a moderated community space where users use anonymous display names to engage, share their stories, and receive support from peers.
<br>

<h2>Platform Walkthrough</h2>

### Application Interface-

<br>

![Image](images/feature1.png)
![Image](images/feature2.png)


<br>
<h2>Meet Panda - Your Pocket Companion 🐼</h2> 
<br/>
<video autoplay loop muted>
  <source src="images/Panda.mp4" type="video/mp4">
  Your browser does not support the video tag.
</video>

<h2>Core Capabilities</h2>

1. <b>Personalized Care:</b> Tailor your experience by selecting specific challenges like anxiety or depression to access relevant mental wellness tools.

2. <b>Panda Mood Conversations:</b> Engage with our interactive companion to monitor your emotional state and receive encouraging feedback.

3. <b>CBT Assessment:</b> Take our Cognitive Behavioral Therapy evaluation to understand your mental wellness and recognize unhelpful thinking patterns.

4. <b>Private Community Space:</b> Join a judgment-free community forum where users connect anonymously, creating a secure environment for authentic sharing and mutual encouragement.

5. <b>Inspiration Cards:</b> Browse through uplifting quotes and practical wellness tips designed to support you during challenging moments.

6. <b>Wellness Resource Hub:</b> Access our curated blog featuring evidence-based articles and strategies for managing stress, depression, and various mental health concerns.

<br>
<h2>Tech Stack</h2>

![Image](images/techStack.png)

</div>

<br>

<h2>Installation Guide</h2>

Clone this repository


```
git clone https://github.com/shauryaverma03 Mental-Health-Companion-App.git
```

Install dependencies using

```
cd landing
npm install
```

The backend service source is not included in this export. Restore its source and verify Firebase token enforcement before publishing.

Install dependencies using

```
flutter pub get
```

Start the Project

```
backend -> nodemon server.js
landing -> npm start
Flutter app (repository root) -> flutter run
```

<h2>About us</h2>

### Team Members

Pre-Final Year Students of Btech Computer Engineering -

1. Shaurya Verma
2. Sachin
3. Mayank

We have created Saathi with our own touch and preferences. Watching many of our close one's into depression is something which can bother any one. This project is close to us and also would be to you!
