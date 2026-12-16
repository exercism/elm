module IsbnVerifier exposing (isValid)

import Parser exposing ((|.), (|=), Parser)


isValid : String -> Bool
isValid isbn =
    case Parser.run isbnParser isbn of
        Ok digits ->
            List.length digits == 10 && checksum digits == 0

        Err _ ->
            False


isbnParser : Parser (List Int)
isbnParser =
    Parser.succeed (++)
        |= digitsParser
        |= checkCharacterParser
        |. Parser.end


digitsParser : Parser (List Int)
digitsParser =
    Parser.chompWhile (\c -> Char.isDigit c || c == '-')
        |> Parser.getChompedString
        |> Parser.map toDigits


checkCharacterParser : Parser (List Int)
checkCharacterParser =
    Parser.oneOf
        [ Parser.succeed [ 10 ] |. Parser.symbol "X"
        , Parser.succeed []
        ]


toDigits : String -> List Int
toDigits =
    String.toList >> List.filterMap (String.fromChar >> String.toInt)


checksum : List Int -> Int
checksum digits =
    digits
        |> List.indexedMap (\index digit -> digit * (10 - index))
        |> List.sum
        |> modBy 11
