<!-- PROJECT TITLE -->
<div>
  <h1 style="bold">
    Saathi - A Modern Approach to Mental Wellness
  </h1>

  <br>

![Saathi mental wellness companion](docs/images/vayu1.png)

  <hr>
</div>

<h2>About This Project</h2>
Saathi AI therapist offers a holistic approach to mental wellness through an intuitive and accessible digital platform. Our solution addresses common mental health challenges including depression, anxiety, and stress by providing diverse therapeutic tools and resources. Through a streamlined authentication process, users gain access to features like personal journaling, guided meditation sessions, and breathing techniques. The platform includes an anonymous community space where individuals can connect, share their journeys, and find mutual support. We've built this to be a safe haven where mental health can be nurtured and managed through personalized, convenient tools.

<h2>AI-Powered Therapy with Fine-Tuned Gemini</h2>

![Gemini project overview](docs/images/WhatsApp%20Image%202025-11-15%20at%2003.42.27.jpeg)

<br>
<br>
<h2>Our Solution Approach</h2>

We've integrated critical mental wellness resources into a unified, seamless experience. Upon authentication, users identify their specific mental health concerns—whether it's depression, stress, or anxiety—and receive customized tools tailored to their needs. The platform encompasses various capabilities including emotional tracking, mindfulness meditation, personal reflection journals, and calming breath work exercises that empower self-directed mental health management.

Beyond self-care tools, we've incorporated a Cognitive Behavioral Therapy (CBT) assessment to help users evaluate their mental state. The platform also facilitates connections with licensed mental health practitioners and hosts a private community space where users can anonymously engage, share their stories, and receive support from peers.
<br>

<h2>Platform Walkthrough</h2>

### Application Interface-

<br>

![Saathi application interface — features](docs/images/feature1.png)
![Saathi application interface — wellness tools](docs/images/feature2.png)


<br>
<h2>Meet Panda - Your Pocket Companion 🐼</h2> 
<br/>
![Meet Panda — your pocket companion](docs/images/Panda.gif)

[Watch the Panda video](docs/images/Pepoo.mp4)

<h2>Core Capabilities</h2>

1. <b>Personalized Care:</b> Tailor your experience by selecting specific challenges like anxiety or depression to access relevant mental wellness tools.

2. <b>Panda Mood Conversations:</b> Engage with our interactive companion to monitor your emotional state and receive encouraging feedback.

3. <b>CBT Assessment:</b> Take our Cognitive Behavioral Therapy evaluation to understand your mental wellness and recognize unhelpful thinking patterns.

4. <b>Private Community Space:</b> Join a judgment-free community forum where users connect anonymously, creating a secure environment for authentic sharing and mutual encouragement.

5. <b>Inspiration Cards:</b> Browse through uplifting quotes and practical wellness tips designed to support you during challenging moments.

6. <b>Wellness Resource Hub:</b> Access our curated blog featuring evidence-based articles and strategies for managing stress, depression, and various mental health concerns.

<br>
<h2>Tech Stack</h2>

![Saathi technology stack](docs/images/techStack.png)

<br>

<h2>Installation Guide</h2>

Clone this repository

```sh
git clone https://github.com/shauryaverma03/Mental-Health-Companion-App.git
cd Mental-Health-Companion-App
```

Install the website dependencies

```sh
cd apps/web
npm install
```

Install the backend dependencies in a separate terminal from the repository root

```sh
cd services/backend
npm install
```

Install the Flutter dependencies in a separate terminal from the repository root

```sh
cd apps/flutter
flutter pub get
```

Start the project from the repository root, using separate terminals

```sh
# Website
cd apps/web && npm start
```

```sh
# Local Firebase Authentication and Firestore emulators
./scripts/start_local_emulators.sh
```

```sh
# Local API
./scripts/start_local_backend.sh
```

```sh
# Flutter app connected to the local services
./scripts/run_local_flutter.sh
```

Local chat uses simulated responses. For the real backend, environment configuration, separate Swift app, tests and Google Play release steps, see the [development guide](docs/DEVELOPMENT.md) and [release requirements](docs/release/GOOGLE_PLAY.md).

<br>

<h2>About us</h2>

### Team Members

Pre-Final Year Students of Btech Computer Engineering -

1. Shaurya Verma
2. Sachin
3. Mayank

We have created Saathi with our own touch and preferences. Watching many of our close one's into depression is something which can bother any one. This project is close to us and also would be to you!

---

The overview above preserves the original project presentation. Panda is an AI wellbeing companion, not a licensed therapist; fine-tuning, live professional booking and production readiness are not verified by this README. See the [current code review](docs/CODE_REVIEW.md) for implementation status.
