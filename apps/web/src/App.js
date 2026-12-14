import React from "react";
import Application from "./Application";

const email = "shauryaverma036@gmail.com";
const mail = "mailto:" + email;
const deletion =
  mail +
  "?subject=Saathi%20account%20deletion&body=" +
  encodeURIComponent(
    "Please delete my Saathi account and associated data. I am sending this from the email address linked to my account.",
  );
export const pages = {
  home: "Saathi — Your mental wellness companion",
  privacy: "Privacy policy",
  "delete-account": "Delete your Saathi account",
  terms: "Terms of use",
  support: "Help & support",
  application: "Application",
};
const link = (key) => (key === "home" ? "/" : "/" + key + "/");
const brand = (
  <a className="brand" href="/">
    <img src="/otterChat.png" alt="" />
    Saathi
  </a>
);
const contact = <a href={mail}>{email}</a>;
const tools = [
  [
    "Mood check-in",
    "Pick the face that feels closest to how you feel today.",
    "M3 12a9 9 0 1 0 18 0 9 9 0 1 0-18 0M9 9v1m6-1v1m-7 4q4 5 8 0",
  ],
  [
    "Personal journal",
    "Write down a thought you want to remember or let go of. Entries stay on your device.",
    "M5 3h14v18H5zM9 3v18m3-13h4m-4 4h3",
  ],
  [
    "Breathing exercises",
    "Follow a gentle visual rhythm when you want a pause.",
    "M2 9h11a3 3 0 1 0-3-3M2 13h17a3 3 0 1 0-3-3M4 17h8a2 2 0 1 1-2 2",
  ],
  [
    "Calming sounds",
    "Choose a sound for a quiet break or a few minutes of focus.",
    "M9 17V5l11-2v12M9 8l11-2M9 17a3 3 0 1 1-6 0 3 3 0 1 1 6 0M20 15a3 3 0 1 1-6 0 3 3 0 1 1 6 0",
  ],
];
function Home() {
  return (
    <>
      <section className="hero wrap">
        <div>
          <span className="eyebrow">Mental wellness for Android</span>
          <h1>
            A little space
            <br /> <em>for yourself.</em>
          </h1>
          <p>
            Check in with your mood, journal a thought, or take a breathing
            break. Saathi is here for the small moments in your day.
          </p>
          <a className="button" href="#explore">
            Explore Saathi <span aria-hidden="true">↓</span>
          </a>
          <small>Coming soon to Google Play</small>
        </div>
        <div className="scene" aria-hidden="true">
          <i>✦</i>
          <i>✦</i>
          <i>✦</i>
          <img alt="" src="/otterChat.png" />
        </div>
      </section>
      <section className="wrap features" id="explore">
        <span className="eyebrow">Inside Saathi</span>
        <h2>What do you need today?</h2>
        <div className="grid">
          {tools.map(([name, description, path]) => (
            <article key={name}>
              <svg aria-hidden="true" viewBox="0 0 24 24">
                <path d={path} />
              </svg>
              <h3>{name}</h3>
              <p>{description}</p>
            </article>
          ))}
        </div>
      </section>
      <section className="wrap callout">
        <div>
          <h2>Your journal stays with you.</h2>
          <p>
            Entries are stored on your device. Keep a copy of anything you want
            to save before clearing app data.
          </p>
        </div>
        <a href="/privacy/">How privacy works →</a>
      </section>
    </>
  );
}
function Privacy() {
  return (
    <>
      <p>
        Shaurya Verma operates Saathi. This policy covers the Android wellness
        app described here and this website. For privacy questions, email{" "}
        {contact}.
      </p>
      <h2>Signing in</h2>
      <p>
        Saathi uses Google Firebase Authentication to create and secure your
        account. It processes your email, account identifier, sign-in
        credentials and technical information such as IP address. Google sign-in
        can also supply your name and profile picture. Saathi does not receive
        your Google password.
      </p>
      <h2>What stays on your device</h2>
      <p>
        Saathi uses secure device storage for journal entries and the name and
        phone number you enter for a trusted buddy. Your mood and assessment
        answers are processed on your device. This release does not send those
        entries or answers to a chat service or community feed.
      </p>
      <h2>External services</h2>
      <p>
        Loading audio, images, fonts or quotes may send your IP address and
        request details to providers including Cloudinary, Google Fonts and
        DummyJSON. Opening a link or using the phone dialer takes you to another
        service with its own privacy practices.
      </p>
      <p>
        This website serves its own images and font. It does not add analytics
        or advertising cookies. The web host may process IP addresses and
        request logs to deliver and protect the site. Emailing support shares
        your email address and message with the developer and email provider.
        Please avoid sending personal health information.
      </p>
      <h2>Retention and deletion</h2>
      <p>
        Account information is kept while the account is active. Firebase says
        it removes authentication system data within 180 days after deletion
        starts and keeps logged IP addresses for a few weeks. See{" "}
        <a href="https://firebase.google.com/support/privacy">
          Firebase privacy information
        </a>
        . Local entries remain until erased on the device. Signing out alone
        does not erase them.
      </p>
      <p>
        <a href="/delete-account/">Request account and data deletion</a> or
        email {contact} about access or corrections. Support correspondence is
        separate from your app account. Mention any correspondence you want
        removed.
      </p>
    </>
  );
}
function Delete() {
  return (
    <>
      <p>
        You can request deletion without installing Saathi. This removes your
        Saathi sign-in and associated account data once ownership is verified
        and deletion is completed. Your Google account remains intact.
      </p>
      <h2>1. Send your request</h2>
      <p>
        From the email address you use for Saathi, write to Shaurya Verma at{" "}
        {contact} with the subject <strong>Saathi account deletion</strong>. Ask
        to delete your account and associated data. Never send passwords,
        verification codes or journal entries.
      </p>
      <a className="button" href={deletion}>
        Open email draft ↗
      </a>
      <p>
        You must send the email to submit the request. If you lost access to
        your email, contact support to discuss verification.
      </p>
      <h2>2. Verify ownership</h2>
      <p>
        The developer may ask you to confirm ownership before proceeding.
        Deletion is permanent. Firebase authentication system data may take up
        to 180 days to clear after deletion starts. See the{" "}
        <a href="/privacy/">privacy policy</a> for details.
      </p>
      <h2>3. Clear local copies</h2>
      <p>
        Email requests cannot erase journals or buddy details remotely. Save
        anything you need first. On each Android device, open Settings → Apps →
        Saathi → Storage → Clear storage. This erases all local Saathi data on
        that device, including other accounts’ local entries. Clearing storage
        alone does not delete your account.
      </p>
    </>
  );
}
function Terms() {
  return (
    <>
      <p>
        By using Saathi, you agree to these terms. Saathi is provided by Shaurya
        Verma for personal reflection and general wellbeing.
      </p>
      <h2>Limits of the app</h2>
      <p>
        Saathi is not a medical device. It does not diagnose, treat, cure or
        prevent any medical condition. Assessments are for reflection only.
        Consult a qualified healthcare professional for medical advice. In an
        emergency contact local emergency services. Saathi does not monitor
        requests for urgent help.
      </p>
      <h2>Your responsibilities</h2>
      <p>
        Keep your sign-in details private. Use only accounts you control and
        obtain permission before storing someone’s contact information. Do not
        interfere with the service or attempt to access another person’s
        information.
      </p>
      <h2>Availability and your data</h2>
      <p>
        Features may change. Audio and links may depend on third-party services.
        Local entries may be lost if you clear storage or change devices. Read
        the <a href="/privacy/">privacy policy</a> and{" "}
        <a href="/delete-account/">account deletion instructions</a>.
      </p>
      <p>Questions? Contact {contact}.</p>
    </>
  );
}
function Support() {
  return (
    <>
      <p>
        For help with Saathi, contact Shaurya Verma at {contact}. Include your
        Android version, Saathi version and what went wrong. Leave out private
        entries, passwords and verification codes.
      </p>
      <h2>Common questions</h2>
      <details>
        <summary>Why can’t I see my journal on a new phone?</summary>
        <p>
          Entries are stored on the original device. Signing in on another phone
          does not transfer them.
        </p>
      </details>
      <details>
        <summary>Why won’t music play?</summary>
        <p>
          Check your internet connection and media volume. Try another track to
          see whether a single recording is unavailable.
        </p>
      </details>
      <details>
        <summary>How do I remove my account?</summary>
        <p>
          Follow the <a href="/delete-account/">account deletion steps</a>. You
          can make a request even after uninstalling Saathi.
        </p>
      </details>
      <h2>Urgent help</h2>
      <p>
        Support email is not monitored for emergencies. If there is immediate
        danger, contact local emergency services.
      </p>
    </>
  );
}
const content = {
  home: Home,
  privacy: Privacy,
  "delete-account": Delete,
  terms: Terms,
  support: Support,
  application: Application,
};
export default function App({ page = "home" }) {
  const Body = content[page];
  return (
    <>
      <a className="skip" href="#main">
        Skip to content
      </a>
      <header className="wrap">
        {brand}
        <nav>
          <a href="/#explore">Features</a>
          <a href="/application/">Application</a>
          <a href="/privacy/">Privacy</a>
          <a href="/support/">Support</a>
        </nav>
      </header>
      <main id="main">
        {page === "home" || page === "application" ? (
          <Body />
        ) : (
          <section className="document">
            <a href="/">← Saathi home</a>
            <h1>{pages[page]}</h1>
            {["privacy", "terms"].includes(page) && (
              <small>Last updated 14 December 2026</small>
            )}
            <Body />
          </section>
        )}
      </main>
      <footer>
        <div className="wrap">
          {brand}
          <div className="links">
            {Object.keys(pages)
              .slice(1).filter(key => key !== "application")
              .map((key) => (
                <a key={key} href={link(key)}>
                  {pages[key]}
                </a>
              ))}
          </div>
          <p>
            Saathi is a wellness companion. It does not provide medical care or
            emergency assistance.
          </p>
          <small>© 2026 Shaurya Verma · {contact}</small>
        </div>
      </footer>
    </>
  );
}
