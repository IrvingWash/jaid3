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

are_arrays_equal :: (a: []$T, b: []T) -> bool {
    if a.count != b.count {
        return false;
    }

    for 0..(a.count - 1) {
        if a[it] != b[it] {
            return false;
        }
    }

    return true;
}

u8_array_to_string :: (array: []u8) -> string {
    return .{
        data = array.data,
        count = array.count,
    };
}
