{
    user,
    mount ? "",
}:
builtins.map (suffix: "d ${mount}/DATA${suffix} 2775 ${user} media -") [
    ""
    "/Cache"
    "/Shows"
    "/Movies"
    "/Peliculas"
    "/Downloads"
    "/Eric"
    "/Eric/Series"
    "/Eric/Peliculas"
    "/Eric/Videos"
]
