# Record Assets

> A small recorder built to crowd-source a voice dataset — so I could train my own speech model for MindChess.

## Context
Swift Student Challenge 2024 — solo project, second year of engineering school.
A companion tool to [MindChess](https://github.com/CharlesProducts/MindChess_SSC24): not a product, a means to an end.

## Why it exists
Apple's speech recognition wasn't good enough in French for MindChess, so I wanted
to train my own CreateML model. That needs data. I put Record Assets on TestFlight
so friends and family could each record from their own phone and collect labeled voice samples from many different voices, fast.

## What it does
- Records short voice samples for a set of target words/moves
- Saves each one as a properly labeled audio file, ready for a CreateML training set
- One button zips the whole set and sends it back to me

## Stack
Swift · AVFoundation (audio capture) · CreateML (target use) · TestFlight (distribution)

## My role
Everything — solo.

## Outcome
I gathered samples, but not enough volume or enough different voices to make the
model reliable, so MindChess shipped on Apple's (customized) recognition instead.
Record Assets did its job; the dataset just wasn't big enough. A useful lesson in
how much data a model actually needs.

## Demo

<p align="center">
  <img src="docs/screenshot-record.png" alt="Recording a sample" width="280">
</p>
