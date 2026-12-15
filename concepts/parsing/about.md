# About

Parsing is the process of transforming text into meaningful data.
Functions from the `String` package are limiting in that regard and regular expressions are difficult to use, so the idiomatic way in Elm to parse is with the [`elm/parser`][elm-parser] package.

## How to think about parsers

Parsing in a functional language like Elm looks quite different from parsing in many other languages, so it is worth getting the big picture first.

- A `Parser a` is a _description_ of how to turn some text into a value of type `a`.
  Nothing happens until you run it with `Parser.run`, which returns a `Result (List Parser.DeadEnd) a`.
- Parsers read the text from left to right, one character at a time, _consuming_ the characters they recognize.
  When a parser has what it needs, it stops, and anything left over in the text is ignored.
- You never write a loop over the characters yourself.
  Instead, you build small parsers for small pieces of the text, and combine them into bigger parsers, like Lego bricks.

If you have written JSON decoders with `Json.Decode`, this will feel familiar: `Parser.succeed`, `Parser.map` and `Parser.oneOf` work in the same way as `Json.Decode.succeed`, `Json.Decode.map` and `Json.Decode.oneOf`.

Here are the parts of `elm/parser` that we will use:

| Function             | What it does                                                                  |
| -------------------- | ----------------------------------------------------------------------------- |
| `run`                | Runs a parser on a string                                                     |
| `int`                | Parses an integer like `42`                                                   |
| `symbol`             | Parses an exact string like `"?"` or `"=>"`                                   |
| `keyword`            | Parses an exact word like `"HAI"`, which must not be followed by a letter     |
| `spaces`             | Skips any number of `' '`, `'\n'` and `'\r'` characters (including zero)      |
| `end`                | Succeeds only if all the text has been consumed                               |
| `succeed`            | Succeeds with a value, without consuming anything                             |
| `(\|=)`              | In a pipeline: run a parser and _keep_ its result                             |
| `(\|.)`              | In a pipeline: run a parser and _ignore_ its result                           |
| `oneOf`              | Tries a list of parsers in order, and uses the first one that succeeds        |
| `map`                | Transforms the result of a parser                                             |
| `chompWhile`         | Consumes characters as long as they satisfy a condition                       |
| `getChompedString`   | Gives you the characters a parser consumed, as a `String`                     |
| `sequence`           | Parses a list of items with separators, like `[1, 2, 3]`                      |

## An example

Let's walk through an example of writing a parser for (a subset of) the programming language [LOLCODE][lolcode].
Let's consider the following commented program:

```
HAI 1                 # program version 1
CAN HAS STDIO?        # import stdio
VISIBLE "HAI WORLD!"  # print "HAI WORLD!"
KTHXBYE               # end of program
```

First, let's write an Elm type to represent the possible commands:

```elm
type Command
    = Version Int
    | Import String
    | Print String
```

Our LOLCODE program can then be modeled as a `List Command`.

### Parser pipelines

Let's start with a parser for the `HAI 1` line:

```elm
versionP : Parser Command
versionP =
    Parser.succeed Version
        |. Parser.keyword "HAI"
        |. Parser.spaces
        |= Parser.int
```

`versionP` is built using a _parser pipeline_.
The pipeline runs each parser in turn, from top to bottom, and each one carries on from where the previous one stopped.

- `Parser.succeed Version` starts the pipeline, with the function that will build our final value.
- `(|.)` means "parse this, but throw away the result".
  `Parser.keyword "HAI"` will consume a "HAI", but that result is ignored.
  `Parser.spaces` will consume any number of spaces, but that will also be ignored.
- `(|=)` means "parse this, and keep the result".
  `Parser.int` will parse an integer, and its value (say `1`) is kept.

The kept values are given, in order, to the function in `Parser.succeed`.
So a pipeline like `Parser.succeed f |= a |= b` works like calling `f resultOfA resultOfB`.
Here, there is one kept value, so the parser succeeds with `Version 1`.

If any one of the parsers in the pipeline fails, the whole parser fails.
A parser can be run with `Parser.run`:

```elm
Parser.run versionP "HAI 1"
    --> Ok (Version 1)
Parser.run versionP "HAI 2"
    --> Ok (Version 2)
Parser.run versionP "BYE 2"
    --> Err [{ problem = ExpectingKeyword "HAI", col = 1, row = 1 }]
Parser.run versionP "HAI MOM"
    --> Err [{ problem = ExpectingInt, col = 5, row = 1 }]
```

A failure is a list of `Parser.DeadEnd`.
Each one tells you _where_ the parser got stuck (`row` and `col`, counting from 1) and _what_ it was expecting to find there.
For example, `{ problem = ExpectingInt, col = 5, row = 1 }` means "on line 1, at the 5th character, I expected an integer", which is where "MOM" starts.

Let's attack the "CAN HAS STDIO?" line with

```elm
importP : Parser Command
importP =
    Parser.succeed Import
        |. Parser.keyword "CAN HAS"
        |. Parser.spaces
        |= packageP
        |. Parser.symbol "?"
```

`importP` is also a parser pipeline, but this time ends with `Parser.symbol` that is suitable for parsing symbols such as "?".

### Chomping

The value that we want to keep (the name of the package to import) is parsed by

```elm
packageP : Parser String
packageP =
    Parser.chompWhile Char.isAlphaNum
        |> Parser.getChompedString
        |> Parser.map String.toLower
```

Since we don't know what the package name will be, we cannot use `Parser.keyword`, so instead we use `Parser.chompWhile` that will consume single characters as long as they satisfy a condition (here, being an alphanumeric character).
`Parser.chompWhile` on its own is a `Parser ()`: it consumes characters, but does not give us anything back.
The chomped characters are then collected by `Parser.getChompedString`, which turns it into a `Parser String`.
In this case, we would like to normalize the package names, so we use `Parser.map` to modify the string contained in the parser and make it lowercase.

```elm
Parser.run importP "CAN HAS STDIO?"
    --> Ok (Import "stdio")
Parser.run importP "CAN HAS StDiO?"
    --> Ok (Import "stdio")
Parser.run importP "CAN HAS STDIO"
    -->  Err [{ problem = ExpectingSymbol "?", col = 14, row = 1 }]
```

Next up, `VISIBLE "HAI WORLD!"` is parsed by

```elm
printP : Parser Command
printP =
    Parser.succeed Print
        |. Parser.keyword "VISIBLE"
        |. Parser.spaces
        |. Parser.symbol "\""
        |= stringP
        |. Parser.symbol "\""

stringP : Parser String
stringP =
    Parser.chompWhile (\c -> c /= '"')
        |> Parser.getChompedString

Parser.run printP "VISIBLE \"HAI WORLD!\""
    --> Ok (Print "HAI WORLD!")
```

### Choosing between parsers

We now have a parser for each command.
Of course, in a general program, the order of these commands cannot be predicted, so we build a generic command parser

```elm
commandP : Parser Command
commandP =
    Parser.oneOf
        [ versionP
        , importP
        , printP
        ]
```

`Parser.oneOf` will try one parser at a time, in the given order.
If a parser fails, the next one is tried, but if it succeeds, its result is returned without trying the remaining parsers.
If all parsers fail, `Parser.oneOf` fails.

```elm
Parser.run commandP "HAI 2"
    --> Ok (Version 2)
Parser.run commandP "CAN HAS STDIO?"
    --> Ok (Import "stdio")
Parser.run commandP "VISIBLE \"HAI WORLD!\""
    --> Ok (Print "HAI WORLD!")
Parser.run commandP "O NOES"
    --> Err [ { problem = ExpectingKeyword "HAI", col = 1, row = 1 }
    --      , { problem = ExpectingKeyword "CAN HAS", col = 1, row = 1 }
    --      , { problem = ExpectingKeyword "VISIBLE", col = 1, row = 1 }
    --      ]
```

Note how each failed attempt produces a `Parser.DeadEnd` that is collected by `Parser.oneOf`.

`Parser.oneOf` is also useful for parsing something that has a few possible values.
In LOLCODE, the booleans are `WIN` and `FAIL`, and since a pipeline can keep _nothing_, we can return a fixed value when a keyword is found:

```elm
booleanP : Parser Bool
booleanP =
    Parser.oneOf
        [ Parser.succeed True |. Parser.keyword "WIN"
        , Parser.succeed False |. Parser.keyword "FAIL"
        ]

Parser.run booleanP "WIN"
    --> Ok True
Parser.run booleanP "FAIL"
    --> Ok False
```

Since `Parser.succeed` always succeeds without consuming anything, putting it last in a `Parser.oneOf` gives a default value for when nothing else matches.
For example, if the version number after `HAI` were optional, with a default of `1`, we could parse it with

```elm
versionNumberP : Parser Int
versionNumberP =
    Parser.oneOf
        [ Parser.int
        , Parser.succeed 1
        ]

Parser.run versionNumberP "3"
    --> Ok 3
Parser.run versionNumberP ""
    --> Ok 1
```

### Parsing lists

To parse a full program, we need to parse several commands sequentially with

```elm
programP : Parser (List Command)
programP =
    Parser.sequence
        { start = ""
        , separator = "\n"
        , end = "KTHXBYE"
        , spaces = Parser.succeed ()
        , item = commandP
        , trailing = Parser.Optional
        }
```

`Parser.sequence` is a very customizable parser with a number of options.

- `start`, `separator` and `end` take strings that come before, between and after the items.
  For parsing an Elm list we would use "[", "," and "]".
  Any of them can be the empty string `""` if there is nothing to parse there.
- `spaces` takes a parser that will skip any spaces around the items and separators.
  For parsing an Elm list we would use `Parser.spaces`.
  But here, the separator is a newline, and `Parser.spaces` consumes newlines too, so it would eat the separator before `Parser.sequence` could see it!
  Instead we use `Parser.succeed ()`, which succeeds immediately without consuming anything.
- `item` takes the parser for each item.
- `trailing` lets us decide if a separator after the last item is `Parser.Forbidden`, `Parser.Mandatory` or `Parser.Optional`.

```elm
Parser.run programP "HAI 2\nCAN HAS STDIO?\nKTHXBYE"
    --> Ok [Version 2, Import "stdio"]
Parser.run programP "KTHXBYE"
    --> Ok []
Parser.run programP "HAI 2\nCAN HAS STDIO?\n"
    --> Err [ { problem = ExpectingKeyword "HAI", col = 1, row = 3 }
    --      , { problem = ExpectingKeyword "CAN HAS", col = 1, row = 3 }
    --      , { problem = ExpectingKeyword "VISIBLE", col = 1, row = 3 }
    --      , { problem = Expecting "KTHXBYE", col = 1, row = 3 }
    --      ]
```

Here is a simpler example, parsing a list of numbers separated by commas, with no start or end, and with spaces allowed anywhere:

```elm
numbersP : Parser (List Int)
numbersP =
    Parser.sequence
        { start = ""
        , separator = ","
        , end = ""
        , spaces = Parser.spaces
        , item = Parser.int
        , trailing = Parser.Forbidden
        }

Parser.run numbersP "1, 2 ,3"
    --> Ok [1, 2, 3]
```

### Parsing everything

When parsers succeed, they stop consuming the string

```elm
Parser.run Parser.int "1"
    --> Ok 1
Parser.run Parser.int "1 BTW VISIBLE \"U SEE NOTHING\""
    --> Ok 1
```

So if we need to make sure we parsed everything in the string, we may use `Parser.end`

```elm
fullProgramP : Parser (List Command)
fullProgramP =
    programP
        |. Parser.spaces
        |. Parser.end

Parser.run fullProgramP "HAI 2\nCAN HAS STDIO?\nKTHXBYE"
    --> Ok [Version 2, Import "stdio"]
Parser.run fullProgramP "HAI 2\nCAN HAS STDIO?\nKTHXBYE\nBTW VISIBLE \"U SEE NOTHING\""
    --> Err [{ problem = ExpectingEnd, col = 1, row = 4 }]
```

### Failing on purpose

Finally, we sometimes need to make a decision to fail a parser depending on its parsed content.
For example, if we needed a parser that failed programs that start with two "HAI" commands in a row, we could use

```elm
singleVersionProgramP : Parser (List Command)
singleVersionProgramP =
    fullProgramP
        |> Parser.andThen
            (\commands ->
                case commands of
                    (Version _) :: (Version _) :: _ ->
                        Parser.problem "Multiple versions defined"

                    _ ->
                        Parser.succeed commands
            )
```

`Parser.andThen` can inspect the content of a parser and returns a new parser depending on its value.
Here, we failed the parser with a custom message using `Parser.problem` in one case, and returned the original value in the other.

```elm
Parser.run singleVersionProgramP "HAI 2\nCAN HAS STDIO?\nKTHXBYE"
    --> Ok [Version 2, Import "stdio"]
Parser.run singleVersionProgramP "HAI 1\nHAI 2\nCAN HAS STDIO?\nKTHXBYE"
    --> Err [{ problem = Problem "Multiple versions defined", col = 8, row = 4 }]
```

## Trying things out

The quickest way to get a feel for parsers is to experiment with them.
If you are working locally, run `elm repl` in your exercise folder (where `elm/parser` is already installed) and try some parsers:

```
> import Parser exposing ((|.), (|=))
> Parser.run Parser.int "42"
Ok 42 : Result (List Parser.DeadEnd) Int
> Parser.run (Parser.int |. Parser.symbol "€") "42"
Err [{ col = 3, problem = ExpectingSymbol "€", row = 1 }]
    : Result (List Parser.DeadEnd) Int
```

The test results show the same `Ok` and `Err` values, so reading the `DeadEnd`s in a failing test is a good way to find out which part of your parser got stuck.

[elm-parser]: https://package.elm-lang.org/packages/elm/parser/latest/Parser
[lolcode]: https://en.wikipedia.org/wiki/LOLCODE
