# Design

## Goal

The goal of this exercise is to teach students how to use `elm/parser`, and to state that this is the idiomatic way of parsing in Elm.

The exercise is deliberately kept small: parsing works very differently in Elm than in most languages students will have used before, so the aim is for students to get a feel for how parsers are described and combined, rather than to cover all of `elm/parser`.
More advanced features, such as `andThen`, are left for practice exercises such as `wordy` and `sgf-parsing`.

## Learning objectives

- Understand parser pipelines
- Parsers: Parser, run
- Building blocks: int, keyword, symbol
- Pipelines: succeed, (|=), (|.)
- Branches: oneOf, map
- Loops: sequence
- Whitespace: spaces
- Chompers: getChompedString, chompWhile
- Reading `DeadEnd` errors

## Out of scope

- Understand backtracking
- Understand tracking context
- Parser.advanced
- [Parsers with error recovery](https://discourse.elm-lang.org/t/parsers-with-error-recovery/6262)
- Building blocks: number, variable
- Building blocks: end (covered in the introduction, but not used in the exercise)
- Pipelines: andThen, problem (covered in the concept's about.md, but not in the introduction)
- Pipelines: lazy
- Branches: backtrackable, commit, token, 
- Loops: loop
- Whitespace: lineComment, multiComment
- Chompers: chompIf, chompUntil, chompUntilEndOr, mapChompedString
- Errors, Indentation, Positions

## Concepts

- `parsing`: Learn the basics of parsing by processing the menu of Paola's Prestigious Pizza

## Prerequisites

- `basics-1`
- `basics-2`
- `booleans`
- `custom-types`
- `json`
- `lists`
- `maybe`
- `partial-application-composition`
- `records`
- `result`
- `strings`

`json` is a prerequisite because `Json.Decode` decoders are built in the same way as parsers (`succeed`, `map`, `oneOf`), and are an easier place to meet this style first.

## Analyzer

- [essential] `priceParser` should use `int` (instead of `number`?)
- [essential] `vegetarianParser` should use `symbol` or `keyword` (both are ok)
- [essential] `vegetarianParser` should use `Parser.oneOf`
- [essential] `wordParser` should use `chompWhile`, `getChompedString`, and `map`
- [essential] `priceTagParser` should use `wordParser` and `priceParser`
- [essential] `ingredientsParser` should use `sequence` and `wordParser`
- [essential] `pizzaParser` should use `wordParser`, `vegetarianParser`, `ingredientsParser` and `priceParser`
- [actionable] `priceParser` should use `symbol` (more appropriate than `keyword` for €)
