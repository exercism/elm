module PaolasPrestigiousPizza exposing
    ( Pizza
    , PriceTag
    , ingredientsParser
    , pizzaParser
    , priceParser
    , priceTagParser
    , vegetarianParser
    , wordParser
    )

import Parser exposing ((|.), (|=), Parser)


type alias PriceTag =
    { name : String
    , price : Int
    }


type alias Pizza =
    { name : String
    , vegetarian : Bool
    , ingredients : List String
    , price : Int
    }


priceParser : Parser Int
priceParser =
    Parser.problem "Please implement this parser"


vegetarianParser : Parser Bool
vegetarianParser =
    Parser.problem "Please implement this parser"


wordParser : Parser String
wordParser =
    Parser.problem "Please implement this parser"


priceTagParser : Parser PriceTag
priceTagParser =
    Parser.problem "Please implement this parser"


ingredientsParser : Parser (List String)
ingredientsParser =
    -- `start`, `end` and `trailing` are already filled in for you,
    -- you need to replace `separator`, `spaces` and `item`.
    Parser.sequence
        { start = ""
        , separator = "Please choose the separator"
        , end = ""
        , spaces = Parser.problem "Please choose a parser for the spaces"
        , item = Parser.problem "Please choose a parser for the items"
        , trailing = Parser.Forbidden
        }


pizzaParser : Parser Pizza
pizzaParser =
    Parser.problem "Please implement this parser"
