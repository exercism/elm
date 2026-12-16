# Hints

## General

- Check out the [`elm/parser` documentation][elm-parser].
- The introduction covers everything you need for this exercise, and the table at the top lists which function does what.
- When a test fails, read the `DeadEnd` in the test output: `col` and `row` tell you where your parser got stuck, and `problem` tells you what it was expecting there.
- If you are working locally, run `elm repl` in the exercise folder, `import Parser exposing ((|.), (|=))`, and try your parsers out with `Parser.run`.

## 1. Parse pizza price

- The [`int` parser][int] is dedicated to parsing integers.
- More than one parser can handle `€`, but [`symbol`][symbol] is the most appropriate.
- The [`(|.)` operator][(|.)] can parse two things in a row but keep only the first one.

## 2. Parse vegetarian indicator

- The [`oneOf` parser][oneOf] can try different possibilities, in order.
- `Parser.succeed True |. Parser.symbol "something"` returns `True` when it finds "something".
- [`Parser.succeed`][succeed] always succeeds without consuming anything, so it makes a good last option in `oneOf`, for when nothing else matched.

## 3. Parse pizza and ingredient names

- This is very similar to `packageP` in the introduction.
- The [`chompWhile` parser][chompWhile] is dedicated to consuming characters that satisfy a condition.
- The [`isAlpha` function][isAlpha] can validate upper case and lower case ASCII characters.
- The [`getChompedString` function][getChompedString] gives you the characters that were chomped.
- The [`map` function][map] can be used to modify the contents of a parser.
- The [`String.toLower` function][toLower] can make a string lowercase.

## 4. Parse a price tag

- Start a parser pipeline with [`Parser.succeed PriceTag`][succeed].
- `Parser.succeed PriceTag |= a |= b` works like calling `PriceTag resultOfA resultOfB`, so you need one [`(|=)`][(|=)] for the name and one for the price, in that order.
- Use [`(|.)`][(|.)] for the parts you need to parse but don't want to keep: the spaces and the dash.
- The [`spaces` parser][spaces] gets rid of any number of spaces, including none at all.
- You can reuse `wordParser` and `priceParser`.

## 5. Parse a list of ingredients

- The [`sequence` parser][sequence] is dedicated to parsing lists of items, and the `numbersP` example in the introduction is very close to what you need.
- The `separator` is the string that goes between the ingredients.
- The [`spaces` parser][spaces] is a good choice for `spaces`, because the ingredients can have spaces around them.
- Each ingredient is a word, so you can reuse `wordParser` for `item`.

## 6. Parse full pizza

- This is a bigger version of `priceTagParser`: start the pipeline with [`Parser.succeed Pizza`][succeed], and keep the name, the vegetarian indicator, the ingredients and the price, in that order, with [`(|=)`][(|=)].
- More than one parser can handle `:` and `-`, but [`symbol`][symbol] is the most appropriate.
- The [`spaces` parser][spaces] is handy to get rid of extra spaces between each part.
- You can reuse `wordParser`, `vegetarianParser`, `ingredientsParser` and `priceParser`.

[elm-parser]: https://package.elm-lang.org/packages/elm/parser/latest/Parser
[int]: https://package.elm-lang.org/packages/elm/parser/latest/Parser#int
[symbol]: https://package.elm-lang.org/packages/elm/parser/latest/Parser#symbol
[oneOf]: https://package.elm-lang.org/packages/elm/parser/latest/Parser#oneOf
[map]: https://package.elm-lang.org/packages/elm/parser/latest/Parser#map
[succeed]: https://package.elm-lang.org/packages/elm/parser/latest/Parser#succeed
[chompWhile]: https://package.elm-lang.org/packages/elm/parser/latest/Parser#chompWhile
[getChompedString]: https://package.elm-lang.org/packages/elm/parser/latest/Parser#getChompedString
[sequence]: https://package.elm-lang.org/packages/elm/parser/latest/Parser#sequence
[(|=)]: https://package.elm-lang.org/packages/elm/parser/latest/Parser#(|=)
[(|.)]: https://package.elm-lang.org/packages/elm/parser/latest/Parser#(|.)
[spaces]: https://package.elm-lang.org/packages/elm/parser/latest/Parser#spaces
[toLower]: https://package.elm-lang.org/packages/elm/core/latest/String#toLower
[isAlpha]: https://package.elm-lang.org/packages/elm/core/latest/Char#isAlpha
