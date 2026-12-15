# Instructions

You are excited to join Paola's Prestigious Pizza as the new restaurant manager.
You have many plans about how to run the place efficiently, and in order to do so, you need some data.
First things first, you need to analyze the menu.

There are many types of pizza on the menu, Paola gave you a list in a text file, with one pizza per line.
Each pizza entry has three components: its name, an optional vegetarian indicator, and a price.

```
Regina: tomato, ham, mushrooms, cantal - 11€
Formaggio (v): tomato, emmental - 8€
...
```

Rather than parsing a whole line in one go, you will write a small parser for each part of a line, and then combine them.
The [`Parser` documentation][parser-docs] describes every function you will need, and the introduction shows how to use them.

## 1. Parse pizza price

The price seems like a good place to start.
All prices are whole numbers in the Euro currency, such as `11€`.

Implement `priceParser` to parse the prices.
Since all prices are in Euro, you don't need to keep track of the currency, although you still need to parse it.

```elm
Parser.run priceParser "8€"
    --> Ok 8
Parser.run priceParser "8"
    --> Err [{ problem = ExpectingSymbol "€", col = 2, row = 1 }]
```

## 2. Parse vegetarian indicator

The vegetarian indicator `"(v)"` is pretty simple too, you decide to do that next!

Implement `vegetarianParser` to parse the indicator.
The parser should return a `Bool`, `True` if the indicator is there and `False` otherwise.

```elm
Parser.run vegetarianParser "(v)"
    --> Ok True
Parser.run vegetarianParser ""
    --> Ok False
```

## 3. Parse pizza and ingredient names

The ingredients and pizza names seem fairly straightforward: they are all single words made out of upper case and lower case ASCII characters, such as `Regina` or `tomato`.

Implement `wordParser` to parse the names.
While you are at it, make all the words lowercase for uniformity.
The parser should stop at the first character that is not a letter, and it is fine for it to return an empty string if there are no letters at all.

```elm
Parser.run wordParser "REGINA"
    --> Ok "regina"
Parser.run wordParser "tomato"
    --> Ok "tomato"
Parser.run wordParser "Formaggio (v)"
    --> Ok "formaggio"
Parser.run wordParser ""
    --> Ok ""
```

## 4. Parse a price tag

Before you tackle a whole line of the menu, you notice the chalkboard outside the restaurant.
It shows today's specials, with just a name and a price, separated by a dash `'-'` and possibly some spaces:

```
Margherita - 7€
```

That is a good chance to practice combining your parsers into a parser pipeline.

Implement `priceTagParser` to parse a price tag into a `PriceTag`.

```elm
Parser.run priceTagParser "Margherita - 7€"
    --> Ok (PriceTag "margherita" 7)
Parser.run priceTagParser "Margherita-7€"
    --> Ok (PriceTag "margherita" 7)
```

## 5. Parse a list of ingredients

Back to the menu.
Ingredients come in a group:

```
tomato, ham, mushrooms, cantal
```

They are single words separated by commas and possibly spaces.

Implement `ingredientsParser` to parse the ingredients.
Some of the code is already there for you, you only need to fill in `separator`, `spaces` and `item`.

```elm
Parser.run ingredientsParser "tomato, emmental"
    --> Ok ["tomato", "emmental"]
Parser.run ingredientsParser "tomato"
    --> Ok ["tomato"]
```

## 6. Parse full pizza

Now that you have all the ingredients, time to make some `Pizza`!

```
Regina: tomato, ham, mushrooms, cantal - 11€
Formaggio (v): tomato, emmental - 8€
```

First you have the pizza name, the optional vegetarian indicator, a colon `':'`, the ingredient list, a dash `'-'` and the price, with possible spaces interspersed.

Implement `pizzaParser` to parse the full pizza.

```elm
Parser.run pizzaParser "Regina: tomato, ham, mushrooms, cantal - 11€"
    --> Ok (Pizza "regina" False ["tomato", "ham", "mushrooms", "cantal"] 11)
```

[parser-docs]: https://package.elm-lang.org/packages/elm/parser/latest/Parser
