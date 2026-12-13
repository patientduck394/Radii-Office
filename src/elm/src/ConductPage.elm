module ConductPage exposing (main)

{-| The Code of Conduct (written for Radii Office)! Each section folds open and shut,
and the chips at the top jump straight to one!
-}

import Browser
import Html exposing (Html, a, button, div, h1, h2, li, nav, p, section, span, text, ul)
import Html.Attributes exposing (attribute, class, href, id, type_)
import Html.Events exposing (onClick)
import Layout
import Set exposing (Set)


{-| A bit of running text: plain words, or a link!
-}
type Bit
    = T String
    | L String String


type Block
    = Para (List Bit)
    | Bullets (List String)


type alias Section =
    { slug : String
    , title : String
    , blocks : List Block
    }


type alias Model =
    { closed : Set String }


type Msg
    = Toggle String
    | Reveal String
    | OpenAll
    | CloseAll


main : Program () Model Msg
main =
    Browser.sandbox { init = { closed = Set.empty }, update = update, view = view }


update : Msg -> Model -> Model
update msg model =
    case msg of
        Toggle slug ->
            if Set.member slug model.closed then
                { model | closed = Set.remove slug model.closed }

            else
                { model | closed = Set.insert slug model.closed }

        Reveal slug ->
            { model | closed = Set.remove slug model.closed }

        OpenAll ->
            { model | closed = Set.empty }

        CloseAll ->
            { model | closed = Set.fromList (List.map .slug sections) }


view : Model -> Html Msg
view model =
    Layout.page Layout.Elsewhere
        [ h1 [ class "conduct-title" ] [ text "Code of Conduct" ]
        , nav [ class "chips", attribute "aria-label" "Sections" ]
            (List.map (\s -> a [ class "chip", href ("#" ++ s.slug), onClick (Reveal s.slug) ] [ text s.title ]) sections
                ++ [ button [ type_ "button", class "chip chip-plain", onClick OpenAll ] [ text "Open all" ]
                   , button [ type_ "button", class "chip chip-plain", onClick CloseAll ] [ text "Fold all" ]
                   ]
            )
        , div [] (List.map (viewSection model) sections)
        ]


viewSection : Model -> Section -> Html Msg
viewSection model s =
    let
        open =
            not (Set.member s.slug model.closed)
    in
    section [ class "card conduct-section", id s.slug ]
        [ h2 []
            [ button
                [ type_ "button"
                , class "fold"
                , onClick (Toggle s.slug)
                , attribute "aria-expanded"
                    (if open then
                        "true"

                     else
                        "false"
                    )
                ]
                [ span [ class "fold-arrow" ]
                    [ text
                        (if open then
                            "▾"

                         else
                            "▸"
                        )
                    ]
                , text s.title
                ]
            ]
        , if open then
            div [ class "conduct-body" ] (List.map viewBlock s.blocks)

          else
            text ""
        ]


viewBlock : Block -> Html Msg
viewBlock block =
    case block of
        Para bits ->
            p [] (List.map viewBit bits)

        Bullets items ->
            ul [] (List.map (\i -> li [] [ text i ]) items)


viewBit : Bit -> Html Msg
viewBit bit =
    case bit of
        T words ->
            text words

        L url label ->
            a [ href url ] [ text label ]



-- THE TEXT


sections : List Section
sections =
    [
      Section "short"
        "The short version"
        [ Para [ T "Be good to each other. Radii Office is made by people, for people. Everyone who shows up is welcome here, whether they came to use an app, report a bug, write code, fix a typo, chat in Phosphor or help a stranger with a spreadsheet." ]
        , Para [ T "If you are ever unsure whether something is okay, picture the person on the other end reading it, and pick the kinder way." ]
        ]
    , Section "hope"
        "What we hope for"
        [ Bullets
            [ "Be kind and patient, especially with people who are new or who are still learning."
            , "Assume good intentions, and ask a question before you assume something bad."
            , "Explain things without making anyone feel small."
            , "Disagree about ideas, not about people."
            , "Give credit to the people whose work you build on."
            , "Say sorry when you get it wrong, and then put it right."
            , "Keep other people's private things private."
            ]
        ]
    , Section "never"
        "What we will not accept"
        [ Bullets
            [ "Harassment, bullying, intimidation or threats of any kind."
            , "Putting people down for who they are, including their race, ethnicity, nationality, religion, gender, sexuality, disability, neurodiversity, body, age or background."
            , "Sexual content or sexual attention that nobody asked for."
            , "Sharing someone's private information or private pictures without their say-so."
            , "Following someone around, or contacting them again and again after they asked you to stop."
            , "Spam, scams, impersonation, or tricking people on purpose."
            , "Encouraging anyone to hurt themselves or other people."
            , "Flooding, raiding or wrecking a space, or breaking other people's work on purpose."
            , "Getting back at someone because they made a report."
            ]
        ]
    , Section "where"
        "Where this applies"
        [ Para [ T "Everywhere the project lives: this website, the source code and its issues and discussions, the Phosphor servers we run, shared designs, documents and workspaces where people work together live, and any event or place where you speak for the project." ]
        , Para [ T "People who run their own Phosphor server, Flowbin workspace or shared design may add rules of their own on top. They can only make things stricter, never looser." ]
        ]
    , Section "care"
        "Looking after each other"
        [ Para [ T "If you see something that is not okay, you do not have to stay quiet. A calm word to the person, a kind message to whoever was hurt, or a report to us all help. You never have to confront anyone to be allowed to report." ]
        ]
    , Section "report"
        "If something happens"
        [ Para
            [ T "Tell us at "
            , L "mailto:team@radii-office.com" "team@radii-office.com"
            , T ". Say what happened, who was involved and where it was, and add links or screenshots if you have them. You can report something that happened to you or something you saw."
            ]
        , Para [ T "Reports go to the maintainers. If a report is about a maintainer, say so, and that person will not see it or have a say in it. We keep reports private, and we only share what is needed to sort things out. Nobody is ever punished for making a report in good faith." ]
        ]
    , Section "action"
        "What we may do"
        [ Para [ T "We try to be fair and to fit the response to what happened. Depending on how serious it was and whether it keeps happening, we may:" ]
        , Bullets
            [ "have a private word and ask for the behavior to stop,"
            , "ask you to edit or remove something,"
            , "mute you or give you a time-out in a space,"
            , "remove you from a space for a while, or for good,"
            , "stop accepting your contributions,"
            , "and, when someone is in danger or the law is involved, contact the authorities or the hosting provider."
            ]
        , Para [ T "We listen to everyone involved before we decide, whenever it is safe to do that." ]
        ]
    , Section "appeal"
        "If you think we got it wrong"
        [ Para [ T "Tell us. A different maintainer will take a fresh look and answer you. We would rather fix a mistake than defend it." ]
        ]
    , Section "credit"
        "About this text"
        [ Para [ T "This Code of Conduct was written for Radii Office. We may improve it over time, and the page always shows the latest version." ]
        , Para [ T "It is released into the public domain (CC0). Copy it, change it and use it for your own project, with no credit needed." ]
        ]
    ]
