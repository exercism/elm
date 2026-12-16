module Tests exposing (tests)

import Expect
import IsbnVerifier
import Test exposing (Test, describe, skip, test)



-- An expected value of true indicates a valid ISBN-10,
-- whereas false means the ISBN-10 is invalid.


tests : Test
tests =
    describe "IsbnVerifier"
        [ -- skip <|
          test "valid isbn" <|
            \() ->
                IsbnVerifier.isValid "3-598-21508-8"
                    |> Expect.equal True
        , skip <|
            test "invalid isbn check digit" <|
                \() ->
                    IsbnVerifier.isValid "3-598-21508-9"
                        |> Expect.equal False
        , skip <|
            test "valid isbn with a check digit of 10" <|
                \() ->
                    IsbnVerifier.isValid "3-598-21507-X"
                        |> Expect.equal True
        , skip <|
            test "check digit is a character other than X" <|
                \() ->
                    IsbnVerifier.isValid "3-598-21507-A"
                        |> Expect.equal False
        , skip <|
            test "invalid check digit in isbn is not treated as zero" <|
                \() ->
                    IsbnVerifier.isValid "4-598-21507-B"
                        |> Expect.equal False
        , skip <|
            test "invalid character in isbn is not treated as zero" <|
                \() ->
                    IsbnVerifier.isValid "3-598-P1581-X"
                        |> Expect.equal False
        , skip <|
            test "X is only valid as a check digit" <|
                \() ->
                    IsbnVerifier.isValid "3-598-2X507-9"
                        |> Expect.equal False
        , skip <|
            test "only one check digit is allowed" <|
                \() ->
                    IsbnVerifier.isValid "3-598-21508-96"
                        |> Expect.equal False
        , skip <|
            test "X is not substituted by the value 10" <|
                \() ->
                    IsbnVerifier.isValid "3-598-2X507-5"
                        |> Expect.equal False
        , skip <|
            test "valid isbn without separating dashes" <|
                \() ->
                    IsbnVerifier.isValid "3598215088"
                        |> Expect.equal True
        , skip <|
            test "isbn without separating dashes and X as check digit" <|
                \() ->
                    IsbnVerifier.isValid "359821507X"
                        |> Expect.equal True
        , skip <|
            test "isbn without check digit and dashes" <|
                \() ->
                    IsbnVerifier.isValid "359821507"
                        |> Expect.equal False
        , skip <|
            test "too long isbn and no dashes" <|
                \() ->
                    IsbnVerifier.isValid "3598215078X"
                        |> Expect.equal False
        , skip <|
            test "too short isbn" <|
                \() ->
                    IsbnVerifier.isValid "00"
                        |> Expect.equal False
        , skip <|
            test "isbn without check digit" <|
                \() ->
                    IsbnVerifier.isValid "3-598-21507"
                        |> Expect.equal False
        , skip <|
            test "check digit of X should not be used for 0" <|
                \() ->
                    IsbnVerifier.isValid "3-598-21515-X"
                        |> Expect.equal False
        , skip <|
            test "empty isbn" <|
                \() ->
                    IsbnVerifier.isValid ""
                        |> Expect.equal False
        , skip <|
            test "input is 9 characters" <|
                \() ->
                    IsbnVerifier.isValid "134456729"
                        |> Expect.equal False
        , skip <|
            test "invalid characters are not ignored after checking length" <|
                \() ->
                    IsbnVerifier.isValid "3132P34035"
                        |> Expect.equal False
        , -- Catch invalid characters in an otherwise valid isbn
          skip <|
            test "invalid characters are not ignored before checking length" <|
                \() ->
                    IsbnVerifier.isValid "3598P215088"
                        |> Expect.equal False
        , skip <|
            test "input is too long but contains a valid isbn" <|
                \() ->
                    IsbnVerifier.isValid "98245726788"
                        |> Expect.equal False
        ]
