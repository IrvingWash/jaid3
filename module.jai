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
    identifier:    [IDENTIFIER_LENGTH]u8;
    version_major: u8;
    version_minor: u8;
    flags:         Header_Flags;
    size:          [4]u8; // Synchsafe size of the whole tag excluding Header and Footer

    IDENTIFIER_LENGTH :: 3;
    SPEC_BYTE_SIZE    :: 10;

    SPEC_IDENTIFIER: [IDENTIFIER_LENGTH]u8 : u8.[#char "I", #char "D", #char "3"];
}

Extended_Header :: struct {
    size:                 [4]u8; // Synchsafe size of the whole Extended Header
    number_of_flag_bytes: u8;
    flags:                u8;
}

Frame :: struct {
    header: Frame_Header;
    body:   union kind: Frame_Id {
        .UNKNOWN,, unknown: void;
        .APIC,,    apic:    Attached_Picture;
        .TIT2,,    tit2:    Text_Information;
        .TPE1,,    tpe1:    Text_Information;
        .TPE2,,    tpe2:    Text_Information;
        .TRCK,,    trck:    Text_Information;
        .TALB,,    talb:    Text_Information;
        .TYER,,    tyer:    Text_Information;
        .TSRC,,    tsrc:    Text_Information;
        .COMM,,    comm:    Comment;
    };

    Attached_Picture :: struct {
        text_encoding: Text_Encoding;
        mime_type:     string;
        picture_type:  Picture_Type;
        description:   string;
        picture_data:  [..]u8;
    }

    Text_Information :: struct {
        text_encoding: Text_Encoding;
        information:   string;
    }

    Comment :: struct {
        text_encoding:             Text_Encoding;
        language:                  string;
        short_content_description: string;
        the_actual_text:           string;

        LANGUAGE_COUNT :: 3;
    }

    Frame_Id :: enum {
        UNKNOWN;
        APIC;
        TIT2;
        TPE1;
        TPE2;
        TRCK;
        TALB;
        TYER;
        TSRC;
        COMM;
    }

    FRAME_ID_NAMES :: #run enum_names(Frame_Id);
}

Frame_Header :: struct {
    id:           [4]u8;
    size:         [4]u8; // Synchsafe for id3v2.4, non-synchsafe for earlier versions, size of the Frame data excluding Frame Header
    status_flags: Frame_Status_Flags;
    format_flags: Frame_Format_Flags;

    SPEC_BYTE_SIZE :: 10;
}

Padding :: struct {
    size: u32;
}

Footer :: struct {
    identifier: [IDENTIFIER_LENGTH]u8;
    version:    [2]u8;
    flags:      Header_Flags;
    size:       [4]u8; // Synchsafe size of the whole tag excluding Header and Footer

    IDENTIFIER_LENGTH :: 3;
    SPEC_BYTE_SIZE    :: 10;

    SPEC_IDENTIFIER: [IDENTIFIER_LENGTH]u8 : u8.[#char "3", #char "D", #char "I"];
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

Text_Encoding :: enum u8 #specified {
    ISO_8859_1 :: 0x00; // Without BOM, NULL-terminated (u8)
    UTF_16     :: 0x01; // With BOM,    NULL-terminated (u16)
    UTF_16BE   :: 0x02; // Without BOM, NULL-terminated (u16)
    UTF_8      :: 0x03; // Without BOM, NULL-terminated (u8)
}

Picture_Type :: enum u8 #specified {
    OTHER                              :: 0x00;
    PIXEL_FILE_ICON_32X32              :: 0x01;
    OTHER_FILE_ICON                    :: 0x02;
    COVER_FRONT                        :: 0x03;
    COVER_BACK                         :: 0x04;
    LEAFLET_PAGE                       :: 0x05;
    MEDIA_EG_LABEL_SIDE_OF_CD          :: 0x06;
    LEAD_ARTIST_LEAD_PERFORMER_SOLOIST :: 0x07;
    ARTIST_PERFORMER                   :: 0x08;
    CONDUCTOR                          :: 0x09;
    BAND_ORCHESTRA                     :: 0x0A;
    COMPOSER                           :: 0x0B;
    LYRYCIST_TEXT_WRITER               :: 0x0C;
    RECORDING_LOCATION                 :: 0x0D;
    DURING_RECORDING                   :: 0x0E;
    DURING_PERFORMANCE                 :: 0x0F;
    MOVIE_VIDEO_SCREEN_CAPTURE         :: 0x10;
    A_BRIGHT_COLOURED_FISH             :: 0x11;
    ILLUSTRATION                       :: 0x12;
    BAND_ARTIST_LOGOTYPE               :: 0x13;
    PUBLISHER_STUDIO_LOGOTYPE          :: 0x14;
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

    // Header ==================================================================
    error:, tag.header = parse_header(data);
    if error {
        return error, tag;
    }
    data += size_of(Header);

    remaining_size := synchsafe_to_plain(tag.header.size);

    // Extended Header =========================================================
    if tag.header.flags & .EXTENDED_HEADER {
        tag.extended_header = some(parse_extended_header(data));

        extended_header_plain_size := synchsafe_to_plain(tag.extended_header.some.size);
        data           += extended_header_plain_size;
        remaining_size -= extended_header_plain_size;
    }

    // Frames ==================================================================
    parsed_frames_size:, tag.frames = parse_frames(
        data,
        remaining_size,
        has_synchsafe_size = tag.header.version_major >= MIN_VERSION_WITH_SYNCHSAFE_FRAME_SIZE,
    );
    data           += parsed_frames_size;
    remaining_size -= parsed_frames_size;

    // Padding =================================================================
    padding := parse_padding(data, remaining_size);
    if padding.size > 0 {
        tag.padding = some(padding);
    }
    data           += padding.size;
    remaining_size -= padding.size;

    // Footer ==================================================================
    if tag.header.flags & .FOOTER_PRESENT {
        tag.footer = some(parse_footer(data));
        data      += size_of(Footer);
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

MAX_SUPPORTED_ID3_MAJOR_VERSION       :: 4;
MIN_VERSION_WITH_SYNCHSAFE_FRAME_SIZE :: 4;

parse_footer :: (data: *u8) -> Footer {
    footer: Footer;
    memcpy(*footer, data, size_of(Footer));

    return footer;
}

parse_padding :: (data: *u8, remaining_size: u32) -> Padding {
    padding: Padding;

    for 0..(remaining_size - 1) {
        if data[it] == 0x00 {
            padding.size += 1;
        } else {
            break;
        }
    }

    return padding;
}

parse_frames :: (
    data:               *u8,
    remaining_size:     u32,
    has_synchsafe_size: bool,
) -> offset: u32, [..]Frame {
    frames: [..]Frame;

    offset: u32;

    while offset + size_of(Frame_Header) <= remaining_size {
        offset_data := data + offset;

        if offset_data.* == 0 {
            break; // Padding encountered
        }

        frame: Frame;
        memcpy(*frame.header, offset_data, size_of(Frame_Header));
        offset_data += size_of(Frame_Header);

        plain_size := ifx has_synchsafe_size
            then synchsafe_to_plain(frame.header.size)
            else non_synchsafe_to_plain(frame.header.size);

        if u8_array_to_string(frame.header.id) == {
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.APIC];
                frame.body.kind = .APIC;
                frame.body.apic = parse_apic(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TIT2];
                frame.body.kind = .TIT2;
                frame.body.tit2 = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TPE1];
                frame.body.kind = .TPE1;
                frame.body.tpe1 = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TPE2];
                frame.body.kind = .TPE2;
                frame.body.tpe2 = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TRCK];
                frame.body.kind = .TRCK;
                frame.body.trck = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TALB];
                frame.body.kind = .TALB;
                frame.body.talb = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TYER];
                frame.body.kind = .TYER;
                frame.body.tyer = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TSRC];
                frame.body.kind = .TSRC;
                frame.body.tsrc = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.COMM];
                frame.body.kind = .COMM;
                frame.body.comm = parse_comment(offset_data, plain_size);
            case;
                print("Unhandled frame id: %\n", u8_array_to_string(frame.header.id));
        }

        array_add(*frames, frame);

        offset += size_of(Frame_Header) + plain_size;
    }

    return offset, frames;
}

parse_comment :: (data: *u8, size: u32) -> Frame.Comment {
    comment: Frame.Comment;

    locator: u32;

    { // Text Encoding
        comment.text_encoding = cast(Text_Encoding, data.*);

        locator += size_of(Text_Encoding);
    }

    { // Language
        comment.language = alloc_string(Frame.Comment.LANGUAGE_COUNT);
        memcpy(comment.language.data, data + locator, comment.language.count);

        locator += cast(u32, comment.language.count);
    }

    char_size := get_char_size(comment.text_encoding);
    bom_size  := get_bom_size(comment.text_encoding);

    { // Short Content Description
        locator += bom_size;

        null_terminator_position := find_null_terminator_position(data + locator, size - locator, char_size);

        comment.short_content_description = alloc_string(null_terminator_position);
        memcpy(comment.short_content_description.data, data + locator, comment.short_content_description.count);

        locator += cast(u32, comment.short_content_description.count);
        locator += char_size;
    }

    { // The Actual Text
        locator += bom_size;

        null_terminator_position := find_null_terminator_position(data + locator, size - locator, char_size);

        comment.the_actual_text = alloc_string(null_terminator_position);
        memcpy(comment.the_actual_text.data, data + locator, comment.the_actual_text.count);

        locator += cast(u32, comment.the_actual_text.count);
        locator += char_size;
    }

    return comment;
}

parse_text_information :: (data: *u8, size: u32) -> Frame.Text_Information {
    text_information: Frame.Text_Information;

    locator: u32;

    { // Text Encoding
        text_information.text_encoding = cast(Text_Encoding, data.*);

        locator += size_of(Text_Encoding);
    }

    char_size := get_char_size(text_information.text_encoding);
    bom_size  := get_bom_size(text_information.text_encoding);

    { // Information
        locator += bom_size;

        null_terminator_position := find_null_terminator_position(data + locator, size - locator, char_size);

        text_information.information = alloc_string(null_terminator_position);
        memcpy(text_information.information.data, data + locator, text_information.information.count);

        locator += cast(u32, text_information.information.count);
        locator += char_size;
    }

    return text_information;
}

parse_apic :: (data: *u8, size: u32) -> Frame.Attached_Picture {
    apic: Frame.Attached_Picture;

    locator: u32;

    { // Text Encoding
      apic.text_encoding = cast(Text_Encoding, data.*);

      locator += size_of(Text_Encoding);
    }

    { // Mime Type
        null_terminator_position := find_null_terminator_position(data + locator, size - locator, 1);

        apic.mime_type = alloc_string(null_terminator_position);
        memcpy(apic.mime_type.data, data + locator, apic.mime_type.count);

        locator += cast(u32, apic.mime_type.count);
        locator += size_of(u8);
    }

    { // Picture Type
        apic.picture_type = cast(Picture_Type, (data + locator).*);

        locator += size_of(Picture_Type);
    }

    char_size := get_char_size(apic.text_encoding);
    bom_size  := get_bom_size(apic.text_encoding);

    { // Description
        locator += bom_size;

        null_terminator_position := find_null_terminator_position(data + locator, size - locator, char_size);

        apic.description = alloc_string(null_terminator_position);
        memcpy(apic.description.data, data + locator, apic.description.count);

        locator += cast(u32, apic.description.count);
        locator += char_size;
    }

    { // Picture data
        array_resize(*apic.picture_data, size - locator);

        memcpy(apic.picture_data.data, data + locator, apic.picture_data.count);

        locator += cast(u32, apic.picture_data.count);
    }

    return apic;
}

parse_extended_header :: (data: *u8) -> Extended_Header {
    extended_header: Extended_Header;
    memcpy(*extended_header, data, size_of(Extended_Header));

    return extended_header;
}

parse_header :: (data: *u8) -> error: string, Header {
    header: Header;
    memcpy(*header, data, size_of(Header));

    if !are_arrays_equal(header.identifier, Header.SPEC_IDENTIFIER) {
        return "Unexpected header identifier", header;
    }

    if header.version_major > MAX_SUPPORTED_ID3_MAJOR_VERSION {
        return "Unexpected version", header;
    }

    if header.flags & .UNSYNCHRONIZATION {
        return "The tag uses unsynchronization, but we don't support it, sorry", header;
    }

    return "", header;
}

find_null_terminator_position :: (data: *u8, size: u32, char_size: u8) -> u32 {
    locator: u32;

    while locator < size {
        is_null_terminator: bool = true;

        for 0..(char_size - 1) {
            if data[locator + it] != 0x00 {
                is_null_terminator = false;
                break;
            }
        }

        if is_null_terminator {
            return locator;
        }

        locator += char_size;
    }

    return size;
}

get_char_size :: (encoding: Text_Encoding) -> u8 {
    if #complete encoding == {
        case .ISO_8859_1;
            return size_of(u8);
        case .UTF_16;
            return size_of(u16);
        case .UTF_16BE;
            return size_of(u16);
        case .UTF_8;
            return size_of(u8);
    }
}

get_bom_size :: (encoding: Text_Encoding) -> u8 {
    if #complete encoding == {
        case .ISO_8859_1;
            return 0;
        case .UTF_16;
            return size_of(u16);
        case .UTF_16BE;
            return 0;
        case .UTF_8;
            return 0;
    }
}

#import "Basic";
#import "File";
#load "utils.jai";
