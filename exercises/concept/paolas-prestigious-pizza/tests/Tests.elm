module Tests exposing (tests)

import Expect
import PaolasPrestigiousPizza exposing (..)
import Parser
import Test exposing (Test, describe, test)


tests : Test
tests =
    describe "PaolasPrestigiousPizza"
        [ describe "1"
            [ test "parse small price" <|
                \() ->
                    Parser.run priceParser "5€"
                        |> Expect.equal (Ok 5)
            , test "parse large price" <|
                \() ->
                    Parser.run priceParser "1234567890€"
                        |> Expect.equal (Ok 1234567890)
            , test "fail without the euro symbol" <|
                \() ->
                    Parser.run priceParser "5"
                        |> Expect.err
            ]
        , describe "2"
            [ test "parse vegetarian indicator" <|
                \() ->
                    Parser.run vegetarianParser "(v)"
                        |> Expect.equal (Ok True)
            , test "parse empty string" <|
                \() ->
                    Parser.run vegetarianParser ""
                        |> Expect.equal (Ok False)
            , test "spaces inside the brakets are invalid" <|
                \() ->
                    Parser.run vegetarianParser "( v )"
                        |> Expect.equal (Ok False)
            ]
        , describe "3"
            [ test "parse pizza name" <|
                \() ->
                    Parser.run wordParser "CAPRESE"
                        |> Expect.equal (Ok "caprese")
            , test "parse ingredient name" <|
                \() ->
                    Parser.run wordParser "tuna"
                        |> Expect.equal (Ok "tuna")
            , test "non lowercase/uppercase ASCII are not included" <|
                \() ->
                    Parser.run wordParser "Formaggio (v)"
                        |> Expect.equal (Ok "formaggio")
            , test "empty strings are valid words" <|
                \() ->
                    Parser.run wordParser ""
                        |> Expect.equal (Ok "")
            ]
        , describe "4"
            [ test "parse a price tag" <|
                \() ->
                    Parser.run priceTagParser "Margherita - 7€"
                        |> Expect.equal (Ok (PriceTag "margherita" 7))
            , test "parse a price tag without spaces" <|
                \() ->
                    Parser.run priceTagParser "Margherita-7€"
                        |> Expect.equal (Ok (PriceTag "margherita" 7))
            , test "parse a price tag with extra spaces" <|
                \() ->
                    Parser.run priceTagParser "Regina    -     11€"
                        |> Expect.equal (Ok (PriceTag "regina" 11))
            , test "fail if dash is missing" <|
                \() ->
                    Parser.run priceTagParser "Margherita 7€"
                        |> Expect.err
            , test "fail if price is missing" <|
                \() ->
                    Parser.run priceTagParser "Margherita -"
                        |> Expect.err
            ]
        , describe "5"
            [ test "parse one ingredient" <|
                \() ->
                    Parser.run ingredientsParser "spinach"
                        |> Expect.equal (Ok [ "spinach" ])
            , test "parse two ingredients" <|
                \() ->
                    Parser.run ingredientsParser "spinach, mozzarella"
                        |> Expect.equal (Ok [ "spinach", "mozzarella" ])
            , test "parse many ingredients" <|
                \() ->
                    Parser.run ingredientsParser "tomato, ham, mushrooms, cantal, eggs"
                        |> Expect.equal (Ok [ "tomato", "ham", "mushrooms", "cantal", "eggs" ])
            , test "parse ingredients with extra spaces" <|
                \() ->
                    Parser.run ingredientsParser "tomato   ,    ham  ,       mushrooms"
                        |> Expect.equal (Ok [ "tomato", "ham", "mushrooms" ])
            , test "ignore non ASCII characters after an ingredient" <|
                \() ->
                    Parser.run ingredientsParser "spinach(fresh from the garden)"
                        |> Expect.equal (Ok [ "spinach" ])
            ]
        , describe "6"
            [ test "parse a vegetarian pizza" <|
                \() ->
                    Parser.run pizzaParser "Formaggio (v): tomato, emmental - 8€"
                        |> Expect.equal (Ok (Pizza "formaggio" True [ "tomato", "emmental" ] 8))
            , test "parse a non-vegetarian pizza" <|
                \() ->
                    Parser.run pizzaParser "Regina: tomato, ham, mushrooms, cantal - 11€"
                        |> Expect.equal (Ok (Pizza "regina" False [ "tomato", "ham", "mushrooms", "cantal" ] 11))
            , test "parse a pizza with extra spaces" <|
                \() ->
                    Parser.run pizzaParser "Regina  :     tomato   ,  ham ,     mushrooms,  cantal   -   11€   "
                        |> Expect.equal (Ok (Pizza "regina" False [ "tomato", "ham", "mushrooms", "cantal" ] 11))
            , test "fail if colon is missing" <|
                \() ->
                    Parser.run pizzaParser "Regina tomato, ham, mushrooms, cantal - 11€"
                        |> Expect.err
            , test "fail if dash is missing" <|
                \() ->
                    Parser.run pizzaParser "Regina: tomato, ham, mushrooms, cantal, 11€"
                        |> Expect.err
            , test "fail if price is missing" <|
                \() ->
                    Parser.run pizzaParser "Regina: tomato, ham, mushrooms, cantal -"
                        |> Expect.err
            ]
        ]
