// https://id3.org/id3v2.4.0-structure
// https://id3.org/id3v2.4.0-frames

/*
""  - exact string
$   - hex
%   - binary
$xx - byte with unknown content
%x  - bit with unknown content
*/

/*
If nothing else is said, strings, including numeric strings and URLs
[URL], are represented as ISO-8859-1 [ISO-8859-1] characters in the
range $20 - $FF. Such strings are represented in frame descriptions
as <text string>, or <full text string> if newlines are allowed. If
nothing else is said newline character is forbidden. In ISO-8859-1 a
newline is represented, when allowed, with $0A only.

Frames that allow different types of text encoding contains a text
encoding description byte. Possible encodings:

 $00   ISO-8859-1 [ISO-8859-1]. Terminated with $00.
 $01   UTF-16 [UTF-16] encoded Unicode [UNICODE] with BOM. All
       strings in the same frame SHALL have the same byteorder.
       Terminated with $00 00.
 $02   UTF-16BE [UTF-16] encoded Unicode [UNICODE] without BOM.
       Terminated with $00 00.
 $03   UTF-8 [UTF-8] encoded Unicode [UNICODE]. Terminated with $00.

Strings dependent on encoding are represented in frame descriptions
as <text string according to encoding>, or <full text string
according to encoding> if newlines are allowed. Any empty strings of
type $01 which are NULL-terminated may have the Unicode BOM followed
by a Unicode NULL ($FF FE 00 00 or $FE FF 00 00).
*/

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
    size:          [4]u8; // Synchsafe size of the whole tag excluding Header and Footer

    SPEC_BYTE_SIZE  :: 10;
    SPEC_IDENTIFIER :: "ID3";
}

Extended_Header :: struct {
    size:                 [4]u8; // Synchsafe size of the whole Extended Header
    number_of_flag_bytes: u8;
    flags:                u8;
}

Frame :: struct {
    header: Frame_Header;
}

Frame_Header :: struct {
    id:           [4]u8;
    size:         [4]u8; // Synchsafe for id3v2.4, non-synchsafe for earlier versions, size of the Frame data excluding Frame Header
    status_flags: Frame_Status_Flags;
    format_flags: Frame_Format_Flags;


    SPEC_BYTE_SIZE :: 10;
}

Padding :: struct {}

Footer :: struct {
    identifier: [3]u8;
    version:    [2]u8;
    flags:      Header_Flags;
    size:       [4]u8; // Synchsafe size of the whole tag excluding Header and Footer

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

Frame_Status_Flags :: enum_flags u8 #specified {
    UNUSED_0                :: 1 << 0;
    UNUSED_1                :: 1 << 1;
    UNUSED_2                :: 1 << 2;
    UNUSED_3                :: 1 << 3;
    READ_ONLY               :: 1 << 4;
    FILE_ALTER_PRESERVATION :: 1 << 5;
    TAG_ALTER_PRESERVATION  :: 1 << 6;
    UNUSED_7                :: 1 << 7;
}

Frame_Format_Flags :: enum_flags u8 #specified {
    DATA_LENGTH_INDICATOR :: 1 << 0;
    UNSYNCHRONIZATION     :: 1 << 1;
    ENCRYPTION            :: 1 << 2;
    COMPRESSION           :: 1 << 3;
    UNUSED_4              :: 1 << 4;
    UNUSED_5              :: 1 << 5;
    GROUPING_IDENTITY     :: 1 << 6;
    UNUSED_7              :: 1 << 7;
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

non_synchsafe_to_plain :: (non_synchsafe: [4]u8) -> u32 {
    return (cast(u32, non_synchsafe[0]) << 24)
        |  (cast(u32, non_synchsafe[1]) << 16)
        |  (cast(u32, non_synchsafe[2]) << 8)
        |   cast(u32, non_synchsafe[3]);
}

synchsafe_to_plain :: (synchsafe: [4]u8) -> u32 {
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

    memcpy(*header, data, size_of(Header));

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
