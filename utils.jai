Option :: union ($T: Type) kind: enum { NONE; SOME; } {
    .NONE,, none: void;
    .SOME,, some: T;
}

some :: (value: $T) -> Option(T) {
    return {
        kind = .SOME,
        some = value,
    };
}
