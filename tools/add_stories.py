#!/usr/bin/env python3
"""One-off: add Stories / Practical work headings, new stories and Scientific Enquiry theory.
Run from the book folder. Backs up each file to _originals/ first (never overwrites a backup)."""
import os
import re
import shutil

CREDIT = ("*Several of these stories are retold from Richard Brock's "
          "[Stories from Physics](https://spark.iop.org/stories-physics) booklets for the Institute of Physics, "
          "which are well worth reading in full.*")

STORIES = {}

STORIES["Inertia.qmd"] = r"""
## Stories to enrich

### From "impetus" to the first law

For nearly two thousand years the common-sense view, inherited from Aristotle, was that things only keep moving while something keeps pushing them. In the 14th century John Buridan tried to rescue the idea with *impetus*: a thrown stone carries a store of "push" that slowly runs out. Galileo got much closer, noting that a ball on a perfectly smooth horizontal surface would have no reason to stop, and Descartes wrote down something very like the modern first law in 1644. Newton took his wording from Descartes, though he was famously irritated by him.

The twist students enjoy is that Newton never wrote $F = ma$. The second law in that form first appears in a paper by Leonhard Euler around 1750, more than sixty years after the *Principia*.

**Reflection:** Most students arrive in our classrooms as Aristotelians. Ask them what keeps a football moving after it leaves your foot, and listen for "impetus".

### The devil's suitcase

George Gamow liked to tell the story of the French physicist Jean Perrin, who packed a spinning aviation gyroscope into a suitcase and handed it in at a Paris railway station. When the porter carrying it tried to turn a corner, the case refused to turn with him and twisted his wrist. The terrified porter dropped it and fled, convinced that the devil himself was inside.

A spinning gyroscope has a lot of angular momentum, and changing its direction needs a torque, so it resists being turned in exactly the way the porter discovered. It's the perfect introduction to the bicycle wheel gyroscope demo below.

### A pound of lead or a pound of feathers?

The old riddle has a real physics answer. Weigh them and they balance, but shake them and they don't feel the same. A large, light object drags a lot of the surrounding air along with it when it accelerates, so its *effective* inertia is a little larger. One simulation found that a small bronze sheet carried along about 0.01 g of air, while a piece of polystyrene of the same mass carried around 0.5 g.

Our brains are fooled in the other direction too. In one study, blindfolded volunteers judged a box containing lead to be heavier than an identical-mass box of feathers on about three quarters of trials.

**Reflection:** Is "mass" the thing you weigh, or the thing that resists acceleration? This is a lovely way into the difference between gravitational and inertial mass at A level.

### Negative mass

Nothing in the equations of motion forbids negative mass, and in 2017 a team at Washington State University produced something that behaves like it. They cooled rubidium atoms to within a whisker of absolute zero to make a Bose–Einstein condensate, then set it up so that, when pushed, part of it accelerated *towards* the push. As one of the researchers put it, it looked as though the rubidium had hit an invisible wall.

It's not that the atoms really have negative mass; their collective behaviour simply mimics it. Even so, it's a great prompt for asking what $F = ma$ would predict if $m$ were negative.

""" + CREDIT + "\n"

STORIES["MiscMechanics.qmd"] = r"""
## Stories to enrich

### Why cats land on their feet

How does a falling cat turn itself the right way up when it has nothing to push against? Angular momentum should be conserved, so it seems impossible. James Clerk Maxwell was interested enough to drop cats at Cambridge to find out, and in 1894 Étienne-Jules Marey settled the matter with a sequence of high-speed photographs of a falling cat.

The answer, later modelled by Stanford physicists as two cylinders joined at the waist, is that the cat twists its front and back halves in opposite directions. One half rotates a lot while the other rotates a little the other way, so the total angular momentum stays at zero and the cat still ends up the right way up.

**Reflection:** A swivel chair and a student pulling their arms in and out can reproduce the trick. Can they turn themselves round without touching anything?

### Murphy's Law and the tumbling toast

In 1995 the physicist Robert Matthews published a serious paper in the *European Journal of Physics* asking why toast always seems to land butter-side down. It isn't the butter. A slice sliding off a table starts to rotate as it tips over the edge, and from a typical table height it only has time to make about half a turn before it hits the floor.

Matthews showed that the table would need to be around 3 m high for the toast to complete a full turn, and argued, tongue only slightly in cheek, that the height of tables is set by the height of humans, which is in turn set by the fundamental constants. His advice for saving breakfast: give the falling toast a smart forward swipe so it leaves the table before it can rotate. The paper won him an Ig Nobel Prize in 1996.

### The wobbly table theorem

André Martin, a theoretical physicist at CERN, was fed up with wobbly tables in the CERN cafeteria. Rather than fold a beer mat, he proved that a square table with equal legs on uneven (but continuous) ground can always be made stable just by rotating it, and that you never need to turn it by more than 90°.

It's an excellent story to tell the next time a student's desk rocks, and a reminder that a lot of good physics starts with someone being mildly annoyed.

### Yo-yo satellites

Spinning a satellite gives it gyroscopic stability against knocks, but at some point you usually want the spin to stop. The neat solution is a "yo-yo de-spin": two masses on cables are wrapped around the spacecraft and then released. As they unwind and swing outwards they carry away most of the angular momentum, and then the cables are cut loose.

The technique has been used since the 1950s, including on NASA's Mars Polar Lander in 1999 and the Mars Exploration Rovers in 2003. It's the spinning skater pulling her arms out, with the arms then thrown away.

""" + CREDIT + "\n"

STORIES["optics.qmd"] = r"""
## Stories to enrich

### Alhazen, the camera obscura and the faked madness

Ibn al-Haytham (Alhazen to medieval Europe) was born in Basra around 965. One version of his life says he boasted that he could control the flooding of the Nile, was summoned to Cairo by the formidable Caliph al-Hakim to do it, realised the project was impossible, and then feigned madness to escape the Caliph's anger. He spent years confined to his house.

Whatever the truth of that, he used the time well. His *Book of Optics* argued, against the Greek idea that the eye sends out rays, that light travels from objects into the eye, and he tested ideas by experiment, including careful work with the camera obscura. Many historians see him as one of the founders of the experimental method.

**Reflection:** A good companion to the camera obscura demo below. What evidence could you collect to decide whether light goes *into* or *out of* the eye?

### Thomas Young and the swans

Thomas Young was a prodigy who read widely in a dozen languages, practised as a doctor and helped decipher the Rosetta Stone. Around 1801 he showed that light passing through two narrow slits produces bands of light and dark, which he explained as waves adding together and cancelling, just like water waves.

Legend has it that the idea came to him watching swans on a pond at Emmanuel College, Cambridge, their overlapping wakes making patterns on the water. The establishment, loyal to Newton's particle theory, was not impressed, and it took the work of Fresnel in France before the wave picture was accepted.

**Reflection:** The ripple tank makes the swan story come alive. Ask students where Young might have seen "dark fringes" on the pond.

### Polarisation from a palace window

In 1808 Étienne-Louis Malus was idly looking at the sunset reflected in the windows of the Luxembourg Palace in Paris through a crystal of Iceland spar. As he turned the crystal, one of the two images it normally produces faded and brightened. Light reflected from glass, he realised, had become polarised.

It was a chance observation, but Malus went on to work out the law for how much polarised light passes through a polariser at different angles, which still bears his name. Students can repeat his observation with a pair of polarising filters and a classroom window.

### Hubble's flawed mirror

When the Hubble Space Telescope sent back its first images in 1990, they were blurred. Its main mirror had been ground beautifully smoothly, but to the wrong shape: it suffered from spherical aberration. The error was about 2 micrometres at the edge, roughly a fiftieth of the width of a human hair.

The investigation traced the problem to the instrument used to test the mirror during manufacture, which had a lens about 1.3 mm out of position. A cruder test had in fact shown the error, but it was dismissed because the precision instrument was trusted more. In 1993 astronauts fitted corrective optics (in effect, a pair of glasses for the telescope) and Hubble went on to transform astronomy.

**Reflection:** A powerful story about checking your instruments, and about what happens when an inconvenient measurement is explained away.

### Snell's window: how fish see anglers

Look up from underwater at a flat surface and the whole sky above is squeezed into a bright circle directly overhead, a cone about 97° across. Outside that circle the surface acts like a mirror, reflecting the bottom, because light hitting it from below at more than the critical angle is totally internally reflected.

Anglers have long known that keeping low on the bank helps. Someone standing near the water's edge appears squashed and distorted at the edge of the fish's "window", but crouch down and you drop out of it altogether.

""" + CREDIT + "\n"

STORIES["NuclearPhysics.qmd"] = r"""
## Stories to enrich

### "Moonshine" and a traffic light in London

In September 1933 *The Times* reported a speech in which Ernest Rutherford dismissed the idea of getting useful energy from atoms as "moonshine". Leo Szilard, a Hungarian physicist who had recently fled Germany, read it and was irritated. Waiting to cross the road at Southampton Row in London, he suddenly saw how it could be done: if a neutron could split a nucleus and release two neutrons, each of those could split another, and the reaction would run away by itself.

Szilard patented the idea of a nuclear chain reaction the following year, years before anyone knew which element might do it. The idea of exponential growth from each "generation" of neutrons is easy to model with dominoes or a spreadsheet.

**Reflection:** Rutherford was the greatest experimental nuclear physicist of his age. What does it tell students that he got this one wrong?

### Lise Meitner's walk in the snow

Lise Meitner, an Austrian Jewish physicist, worked with the chemist Otto Hahn in Berlin for thirty years. In 1938 she had to flee Nazi Germany, escaping via the Netherlands to Sweden. A few months later Hahn wrote to her with a baffling result: bombarding uranium with neutrons seemed to produce barium, an element about half its size.

Over Christmas 1938, walking in the snow with her nephew Otto Frisch, Meitner worked out what was happening. The uranium nucleus was wobbling like a liquid drop and splitting in two, and using $E = mc^2$ she calculated the energy released, about 200 MeV per nucleus. Frisch borrowed the biologists' word for cell division and called it *fission*.

Hahn alone received the 1944 Nobel Prize in Chemistry. Meitner was nominated dozens of times but never won. Element 109, meitnerium, is named after her.

### A nuclear reactor in a balloon

The first nuclear reactor, Chicago Pile-1, was built under the stands of a disused sports field at the University of Chicago and first went critical on 2 December 1942. It was a pile of graphite blocks and uranium, and in case air in the gaps absorbed too many neutrons the team ordered a huge square balloon of rubberised fabric from the Goodyear company to enclose it so the air could be pumped out. Goodyear was reportedly mystified by the order. In the end it wasn't needed.

The safety systems were reassuringly low-tech: a control rod held up by a rope, with a man standing by with an axe to cut it, and a "suicide squad" ready to pour cadmium solution over the pile if all else failed.

### Chadwick's wrong queue

James Chadwick, who discovered the neutron in 1932, only became a physicist by accident. He went to enrol for mathematics at Manchester University, joined the wrong queue, and was too shy to admit his mistake when he reached the front, so he signed up for physics instead.

His luck didn't always hold. He was in Germany when the First World War broke out and spent the war interned in a prison camp near Berlin. Even there he carried on doing experiments, at one point using a brand of toothpaste that contained a radioactive thorium compound as his source.

""" + CREDIT + "\n"

SCI_THEORY = r"""
## Basic Theory

The language of scientific enquiry is examined in every specification, and students (and textbooks) use the words loosely. These are the definitions worth being precise about.

### Variables

-   **Independent variable:** the quantity you deliberately change.
-   **Dependent variable:** the quantity you measure to see the effect.
-   **Control variables:** everything else that could affect the result and must be kept the same.
-   **Continuous** variables can take any value (length, time, temperature); **categoric** variables come in categories (type of material, colour).

### Hypotheses and predictions

-   A **hypothesis** is a proposed explanation that can be tested.
-   A **prediction** is a specific outcome the hypothesis says should happen: "if... then...".
-   A good hypothesis can, in principle, be shown to be wrong. An experiment that could never disagree with it is not testing it.

### Quality of data

-   **Accurate:** close to the true value.
-   **Precise:** repeated readings are close to each other (little spread).
-   **Repeatable:** the same person, using the same method and equipment, gets similar results.
-   **Reproducible:** a different person, or a different method or equipment, gets similar results.
-   **Valid:** the experiment actually tests what it claims to (it is a fair test, and the right variable is being measured).
-   **Resolution:** the smallest change an instrument can show.

### Errors and uncertainty

-   **Random errors** cause readings to scatter either side of the true value. They are reduced by repeating and averaging.
-   **Systematic errors** shift every reading the same way (a zero error, a mis-calibrated meter, parallax from the same angle). Repeating does **not** remove them.
-   **Anomalous results** don't fit the pattern. They should be checked and repeated, not quietly deleted.
-   The **uncertainty** in a mean can be estimated as half the range of the repeated readings:

$$
\text{uncertainty} \approx \frac{\text{maximum} - \text{minimum}}{2}
$$

-   **Percentage uncertainty:**

$$
\text{percentage uncertainty} = \frac{\text{uncertainty}}{\text{measured value}} \times 100\%
$$

-   When quantities are multiplied or divided, their percentage uncertainties add. When a quantity is raised to a power, its percentage uncertainty is multiplied by that power.

### Drawing conclusions

-   **Correlation is not causation:** two things changing together does not prove that one causes the other.
-   A **line of best fit** shows the trend. A straight line through the origin shows direct proportionality.
-   A conclusion should say what the data show *and* how confident you can be, given the uncertainties.

### Summary Table

| Term | Meaning |
|------------------|------------------------------------------------|
| Independent variable | What you change |
| Dependent variable | What you measure |
| Control variable | What you keep the same |
| Accurate | Close to the true value |
| Precise | Little spread in repeated readings |
| Repeatable | Same person, same method, similar results |
| Reproducible | Different person or method, similar results |
| Random error | Scatter either side; reduced by repeating |
| Systematic error | Consistent shift; not reduced by repeating |
| Uncertainty | Range within which the true value probably lies |
"""

STORIES["Scientific.qmd"] = r"""
## Stories to enrich

### N-rays: the radiation that wasn't there

In 1903, a few years after the discovery of X-rays, the respected French physicist René Blondlot announced a new kind of radiation, which he named N-rays after his home city of Nancy. Detecting them meant watching for a tiny brightening of a faint spark or a glowing screen in a darkened room. Soon dozens of other scientists were reporting N-rays from all sorts of sources, including the human body, and hundreds of papers were published.

Others couldn't find them at all. In 1904 the American physicist Robert Wood visited Blondlot's laboratory. During a demonstration in the dark, Wood quietly removed the prism that was supposed to be splitting the N-rays into a spectrum. Blondlot carried on reading off his measurements regardless. Wood's report in *Nature* ended the affair.

**Reflection:** Nobody was lying. Why might honest, skilled scientists "see" something that isn't there, and what does a blind test protect against?

### The neutrinos that broke the speed limit (or didn't)

In September 2011 the OPERA experiment, which fired neutrinos from CERN near Geneva through the Earth to a detector under the Gran Sasso mountain in Italy, announced that they seemed to be arriving about 60 nanoseconds faster than light would. If true, it would have overturned special relativity.

To their great credit, the team didn't claim a discovery. They said they couldn't find their mistake and asked the rest of the physics community to help. A few months later the culprit turned up: a fibre-optic cable carrying the timing signal hadn't been plugged in properly. With it fixed, the neutrinos obeyed the speed limit after all.

**Reflection:** Extraordinary claims need extraordinary evidence. This is a perfect story for discussing systematic errors.

### Testing Einstein with an eclipse

General relativity predicted that the Sun's gravity should bend starlight passing close to it by about 1.75 arcseconds, twice the value you get from Newtonian reasoning. The only way to see stars that close to the Sun is during a total eclipse, so in 1919 two British expeditions set out: one to Sobral in Brazil and one, led by Arthur Eddington, to the island of Príncipe off the west coast of Africa.

On the day, Príncipe was clouded over until the last minutes of totality, and only a few of Eddington's photographic plates were usable. When the star positions were compared with photographs of the same stars taken at night, months away from the eclipse, the shifts matched Einstein rather than Newton, and Einstein became a household name almost overnight.

**Reflection:** Some historians have since argued about whether the data were really good enough to decide the question. That makes it a great case study in how evidence, uncertainty and expectation interact.

### Ravens at the gravitational wave detector

The LIGO detectors are sensitive enough to measure a change in length of a fraction of the width of a proton. In 2017 the team at one site noticed unexplained glitches in their data. After a careful hunt they found the culprit: ravens had worked out that they could peck at the frost forming on a cold pipe, and the vibrations were showing up in the measurements. Insulating the pipe solved the problem.

It's a lovely reminder that real investigations always have to rule out mundane explanations before reaching for exotic ones.

""" + CREDIT + "\n"


def backup(path):
    os.makedirs("_originals", exist_ok=True)
    dst = os.path.join("_originals", os.path.basename(path))
    if not os.path.exists(dst):
        shutil.copy2(path, dst)


def insert_before(lines, pred, block):
    for i, l in enumerate(lines):
        if pred(i, l):
            return lines[:i] + block.strip("\n").split("\n") + [""] + lines[i:]
    raise SystemExit("insertion point not found")


DEMO_HEADING = "## Practical work and Demos\n"


def process(fname, pred):
    lines = open(fname, encoding="utf-8").read().split("\n")
    if any(l.startswith("## Stories to enrich") for l in lines):
        print(fname, "already has stories, skipped")
        return
    backup(fname)
    block = STORIES[fname] + "\n" + DEMO_HEADING
    lines = insert_before(lines, pred, block)
    open(fname, "w", encoding="utf-8").write("\n".join(lines))
    print("updated", fname)


def main():
    # 1. typo
    for f in sorted(os.listdir(".")):
        if f.endswith(".qmd"):
            s = open(f, encoding="utf-8").read()
            if "enritch" in s:
                backup(f)
                open(f, "w", encoding="utf-8").write(s.replace("enritch", "enrich"))
                print("typo fixed", f)

    # 2. chapters missing stories / demo headings
    process("Inertia.qmd", lambda i, l: l.startswith("+---") or l.startswith("##### 1."))
    process("MiscMechanics.qmd", lambda i, l: re.match(r"^1\.\s+Strength", l))
    process("NuclearPhysics.qmd", lambda i, l: l.startswith("### 1. Simple atom"))
    process("optics.qmd", lambda i, l: l.strip() == "GENERAL OPTICS")

    # 3. Scientific: theory + stories, demo heading renamed
    f = "Scientific.qmd"
    s = open(f, encoding="utf-8").read()
    if "## Basic Theory" not in s:
        backup(f)
        s = s.replace("## Classic Scientific Method Demos",
                      SCI_THEORY.strip() + "\n\n" + STORIES[f].strip() + "\n\n"
                      "## Practical work and Demos\n\nClassic investigations for teaching the scientific method.", 1)
        open(f, "w", encoding="utf-8").write(s)
        print("updated", f)


if __name__ == "__main__":
    main()
