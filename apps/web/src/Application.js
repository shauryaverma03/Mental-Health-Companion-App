import React from "react";
import PlayLink from "./PlayLink";

const screens = [
  ["appSs1", "Welcome", "Saathi welcome screen with a meditation illustration"],
  ["appSs2", "Mood check-in", "Mood scale with five faces and a slider"],
  ["appsS3", "Meditation", "Meditation timer with start and resume controls"],
  ["appsS4", "Find support", "Professional contact list with call buttons"],
  ["appsS5", "Self-assessment", "Example assessment results with a score summary"],
  ["appsS6", "Affirmations", "An affirmation over a photograph of a forest trail"],
];

export default function Application() {
  return (
    <section className="tour wrap">
      <span className="eyebrow">Application preview</span>
      <h1>Take a look <em>inside Saathi.</em></h1>
      <p>Watch the 44-second tour or select a screen to see it up close.
        These previews show an earlier version of the app.</p>
      <div className="showcase">
        <div className="movie">
          <video controls playsInline preload="metadata" aria-label="Saathi app walkthrough"
            src="/Pepoo.mp4" poster="/appSs1.jpeg">
            <a href="/Pepoo.mp4">Open the walkthrough video</a>
          </video>
          <strong>App walkthrough</strong>
        </div>
        <div className="shots">
          {screens.map(([id,title,alt]) => (
            <a key={id} href={'/'+id+'.jpeg'} aria-label={'Enlarge '+title}>
              <img src={'/'+id+'.jpeg'} alt={alt}/>
              <span>{title}</span>
            </a>
          ))}
        </div>
      </div>
      <PlayLink />
      <small><a href="/#explore">← Explore the features</a></small>
    </section>
  );
}
