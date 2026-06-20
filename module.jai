/*
""  - exact string
$   - hex
%   - binary
$xx - byte with unknown content
%x  - bit with unknown content
*/

Synchsafe :: #type,isa [4]u8;

Tag :: struct {
    header:         Header;
    extended_header: Option(Extended_Header);
    frames:          [..]Frame;
    padding:         Option(Padding);
    footer:          Option(Footer);
}

Header :: struct {
    identifier:    [3]u8;
    version_major: u8;
    version_minor: u8;
    flags:         Header_Flags;
    size:          Synchsafe;

    SPEC_BYTE_SIZE  :: 10;
    SPEC_IDENTIFIER :: "ID3";
}

Extended_Header :: struct {
    size:                 Synchsafe;
    number_of_flag_bytes: u8;
    flags:                u8;
}

Frame :: struct {}

Padding :: struct {}

Footer :: struct {
    identifier: [3]u8;
    version:    [2]u8;
    flags:      Header_Flags;
    size:       Synchsafe;

    SPEC_BYTE_SIZE  :: 10;
    SPEC_IDENTIFIER :: "3DI";
}

Header_Flags :: enum_flags u8 #specified {
    UNUSED_0               :: 1 << 0;
    UNUSED_1               :: 1 << 1;
    UNUSED_2               :: 1 << 2;
    UNUSED_3               :: 1 << 3;
    FOOTER_PRESENT         :: 1 << 4;
    EXPERIMENTAL_INDICATOR :: 1 << 5;
    EXTENDED_HEADER        :: 1 << 6;
    UNSYNCHRONIZATION      :: 1 << 7;
}

get_id3_tag :: (path: string) -> error: string, Tag {
    data, ok := read_entire_file(path);
    if !ok {
        return sprint("Failed to read file at %", path), .{};
    }
    defer free(data);

    error, tag := get_id3_tag(data.data);
    if error {
        return error, tag;
    }

    return "", tag;
}

get_id3_tag :: (data: *u8) -> error: string, Tag {
    tag: Tag;
    offset: u32;

    // Header ==================================================================
    error:, tag.header = parse_header(data);
    if error {
        return error, tag;
    }
    offset += size_of(Header);

    remaining_size := synchsafe_to_plain(tag.header.size);

    // Extended Header =========================================================
    if tag.header.flags & .EXTENDED_HEADER {
        tag.extended_header = some(parse_extended_header(data + offset));

        extended_header_plain_size := synchsafe_to_plain(tag.extended_header.some.size);
        offset         += extended_header_plain_size;
        remaining_size -= extended_header_plain_size;
    }

    return "", tag;
}

synchsafe_to_plain :: (synchsafe: Synchsafe) -> u32 {
    return (cast(u32, synchsafe[0]) << (24 - 3))
        |  (cast(u32, synchsafe[1]) << (16 - 2))
        |  (cast(u32, synchsafe[2]) << (8  - 1))
        |   cast(u32, synchsafe[3]);
}



#scope_file

MAX_SUPPORTED_ID3_MAJOR_VERSION :: 4;

parse_extended_header :: (data: *u8) -> Extended_Header {
    extended_header: Extended_Header;

    memcpy(*extended_header, data, size_of(Extended_Header));

    return extended_header;
}

parse_header :: (data: *u8) -> error: string, Header {
    header: Header;

    memcpy(*header, data, Header.SPEC_BYTE_SIZE);

    identifier := string.{
        data  = header.identifier.data,
        count = header.identifier.count,
    };

    if identifier != Header.SPEC_IDENTIFIER {
        return "Unexpected identifier in header", header;
    }

    if header.version_major > MAX_SUPPORTED_ID3_MAJOR_VERSION {
        return "Unexpected version", header;
    }

    if header.flags & .UNSYNCHRONIZATION {
        return "The tag uses unsynchronization, but we don't support it, sorry", header;
    }

    return "", header;
}

#import "Basic";
#import "File";
#load "utils.jai";
