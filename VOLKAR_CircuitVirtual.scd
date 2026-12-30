(
s.waitForBoot({
var win, green, dark, panel, white, patterns, trackNames, stepBtns, selectedTrack, currentStep, playing, bpm, seqTask, playBtn, bpmText, trackBtns, padDef, cleanup, refreshPlayhead, page, pageBtn;
green = Color(1.0, 0.45, 0.05); dark = Color(0.07, 0.07, 0.07); panel = Color(0.16, 0.16, 0.16); white = Color(0.95, 0.95, 0.95);
selectedTrack = 0; page = 0; currentStep = 0; playing = false; bpm = 148;
trackNames = ["ASH KICK", "INDUSTRIAL SNARE", "HAT CLOSED", "HAT OPEN", "TRIBAL PERC", "SUB BASS"];
patterns = [
[1,0,0,0, 1,0,0,0, 1,0,0,0, 1,0,0,1],
[0,0,0,0, 1,0,0,0, 0,0,0,0, 1,0,0,0],
[1,0,1,0, 1,0,1,0, 1,0,1,0, 1,0,1,1],
[0,0,0,0, 0,0,1,0, 0,0,0,0, 0,0,1,0],
[1,0,0,1, 0,0,1,0, 1,0,0,1, 0,1,0,0],
[1,0,0,0, 0,0,1,0, 1,0,0,0, 0,0,1,0]
];
SynthDef(\volkarAshKick, { |out = 0, amp = 0.92, freq = 48|
var pitch, body, sub, click, metal, sig;
pitch = EnvGen.kr(Env([freq * 4.2, freq * 1.6, freq], [0.008, 0.075], \exp));
body = SinOsc.ar(pitch) * EnvGen.kr(Env.perc(0.001, 0.40, 1, -4));
sub = SinOsc.ar(freq) * EnvGen.kr(Env.perc(0.003, 0.44, 0.8, -4));
click = HPF.ar(WhiteNoise.ar(0.6), 2200) * EnvGen.kr(Env.perc(0.001, 0.014));
metal = BPF.ar(PinkNoise.ar(0.4), 820, 0.35) * EnvGen.kr(Env.perc(0.001, 0.05));
sig = (body * 0.95) + (sub * 0.62) + (click * 0.16) + (metal * 0.10);
sig = Limiter.ar((sig * 1.45).tanh * amp, 0.96);
DetectSilence.ar(sig, 0.001, 0.1, doneAction: 2);
Out.ar(out, sig ! 2);
}).add;
SynthDef(\volkarIndSnare, { |out = 0, amp = 0.52|
var noise, body, snap, sig;
noise = BPF.ar(WhiteNoise.ar(1), 2100, 0.65) * EnvGen.kr(Env.perc(0.001, 0.15, 1, -3));
body = SinOsc.ar(185) * EnvGen.kr(Env.perc(0.001, 0.085, 0.7, -3));
snap = HPF.ar(WhiteNoise.ar(0.6), 4500) * EnvGen.kr(Env.perc(0.001, 0.03));
sig = (noise * 0.62) + (body * 0.55) + (snap * 0.22);
sig = Limiter.ar(sig * amp, 0.94);
DetectSilence.ar(sig, 0.001, 0.1, doneAction: 2);
Out.ar(out, sig ! 2);
}).add;
SynthDef(\volkarHat, { |out = 0, amp = 0.30, open = 0|
var sig, dur;
dur = open.linlin(0, 1, 0.04, 0.30);
sig = HPF.ar(Pulse.ar([5870, 7920, 10140, 12480], 0.32).sum * 0.22 + WhiteNoise.ar(0.35), 7200);
sig = sig * EnvGen.kr(Env.perc(0.001, dur, 1, -3)) * amp;
DetectSilence.ar(sig, 0.001, 0.1, doneAction: 2);
Out.ar(out, sig ! 2);
}).add;
SynthDef(\volkarTribal, { |out = 0, amp = 0.62, freq = 196|
var exciter, membrane, tone, slap, sig;
exciter = PinkNoise.ar(1) * EnvGen.kr(Env.perc(0.001, 0.012));
membrane = DynKlank.ar(`[[freq, freq * 1.59, freq * 2.14, freq * 2.65, freq * 3.42], [0.55, 0.34, 0.22, 0.13, 0.07], [0.55, 0.38, 0.26, 0.17, 0.10]], exciter);
tone = SinOsc.ar(freq) * EnvGen.kr(Env.perc(0.001, 0.30, 0.55, -3));
slap = BPF.ar(WhiteNoise.ar(0.5), 2600, 0.7) * EnvGen.kr(Env.perc(0.001, 0.025));
sig = (membrane * 0.85) + tone + (slap * 0.18);
sig = Limiter.ar(sig * amp, 0.94);
DetectSilence.ar(sig, 0.001, 0.1, doneAction: 2);
Out.ar(out, sig ! 2);
}).add;
SynthDef(\volkarSubBass, { |out = 0, amp = 0.66, freq = 43.65|
var sig;
sig = (SinOsc.ar(freq) * 0.92) + (SinOsc.ar(freq * 2) * 0.14);
sig = sig * EnvGen.kr(Env.perc(0.004, 0.36, 1, -3)) * amp;
sig = Limiter.ar(sig, 0.94);
DetectSilence.ar(sig, 0.001, 0.1, doneAction: 2);
Out.ar(out, sig ! 2);
}).add;
win = Window("VOLKAR — CIRCUIT VIRTUAL", Rect(80, 80, 1180, 680)).background_(dark).front;
StaticText(win, Rect(28, 18, 760, 42)).string_("VOLKAR  CIRCUIT VIRTUAL").font_(Font("Helvetica-Bold", 30)).stringColor_(green);
bpmText = StaticText(win, Rect(900, 24, 250, 36)).string_("148 BPM").font_(Font("Helvetica-Bold", 24)).stringColor_(white).align_(\right);
playBtn = Button(win, Rect(28, 78, 180, 48)).states_([["▶ PLAY", dark, green], ["■ STOP", white, Color(0.45, 0.05, 0.02)]]).font_(Font("Helvetica-Bold", 18)).action_({ |b| playing = b.value == 1; refreshPlayhead.value; });
Slider(win, Rect(240, 92, 520, 24)).value_(0.62).knobColor_(green).background_(panel).action_({ |sl|
bpm = sl.value.linlin(0, 1, 110, 175).round(1);
bpmText.string = bpm.asString ++ " BPM";
});
pageBtn = Button(win, Rect(790, 78, 170, 48)).states_([["PADS 1-8", white, panel], ["PADS 9-16", dark, green]]).font_(Font("Helvetica-Bold", 16)).action_({ |b| page = b.value; });
StaticText(win, Rect(980, 88, 170, 30)).string_("INDUSTRIAL HARD TECHNO + CONGA").font_(Font("Helvetica-Bold", 15)).stringColor_(green).align_(\right);
trackBtns = Array.newClear(6); stepBtns = Array.fill(6, { Array.newClear(16); });
trackNames.do({ |name, t|
trackBtns[t] = Button(win, Rect(28, 150 + (t * 72), 190, 54)).states_([[name, white, panel], [name, dark, green]]).font_(Font("Helvetica-Bold", 12)).action_({
selectedTrack = t;
trackBtns.do({ |other, j| other.value = if(j == t, 1, 0); });
});
16.do({ |step|
stepBtns[t][step] = Button(win, Rect(238 + (step * 57), 150 + (t * 72), 50, 54)).states_([[(step + 1).asString, white, panel], [(step + 1).asString, dark, green], [(step + 1).asString, white, Color(0.85, 0.05, 0.05)]]).font_(Font("Helvetica-Bold", 16)).action_({ |b|
if(b.value < 2, { patterns[t][step] = b.value; });
});
stepBtns[t][step].value = patterns[t][step];
});
});
trackBtns[0].value = 1;
refreshPlayhead = {
{
6.do({ |t|
16.do({ |step|
stepBtns[t][step].value = if(playing && (step == currentStep), 2, patterns[t][step]);
});
});
}.defer;
};
StaticText(win, Rect(28, 600, 1120, 36)).string_("CREATED BY VOLKAR  ·  ASH KICKS  ·  INDUSTRIAL SNARE  ·  TRIBAL PERCUSSION  ·  SUB BASS").font_(Font("Helvetica-Bold", 15)).stringColor_(white).align_(\center);
MIDIClient.init; MIDIIn.connectAll;
padDef = MIDIFunc.noteOn({ |vel, num|
var step;
if((num >= 36) && (num <= 43), {
step = (num - 36) + (page * 8);
patterns[selectedTrack][step] = 1 - patterns[selectedTrack][step];
{ stepBtns[selectedTrack][step].value = patterns[selectedTrack][step]; }.defer;
});
});
seqTask = Task({
loop {
var stepTime, tribalFreqs;
stepTime = 60 / bpm / 4;
if(playing, {
tribalFreqs = [174.61, 196, 220, 261.63];
if(patterns[0][currentStep] == 1, { Synth(\volkarAshKick, [\amp, 0.92, \freq, 48]); });
if(patterns[1][currentStep] == 1, { Synth(\volkarIndSnare, [\amp, 0.48]); });
if(patterns[2][currentStep] == 1, { Synth(\volkarHat, [\amp, 0.30, \open, 0]); });
if(patterns[3][currentStep] == 1, { Synth(\volkarHat, [\amp, 0.34, \open, 1]); });
if(patterns[4][currentStep] == 1, { Synth(\volkarTribal, [\amp, 0.52, \freq, tribalFreqs[currentStep % 4]]); });
if(patterns[5][currentStep] == 1, { Synth(\volkarSubBass, [\amp, 0.62, \freq, 43.65]); });

refreshPlayhead.value;
currentStep = (currentStep + 1) % 16;
});
stepTime.wait;
}
}).play;
cleanup = { seqTask.stop; padDef.free; };
win.onClose = cleanup;
});
)
