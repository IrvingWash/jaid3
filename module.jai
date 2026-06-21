Tag :: struct {
    header:         Header;
    extended_header: Option(Extended_Header);
    frames:          [..]Frame;
    padding:         Option(Padding);
    footer:          Option(Footer);

    allocator: Allocator;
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
        .UFID,,    ufid:    Unique_File_Identifier;                   // Unique file identifier
        .APIC,,    apic:    Attached_Picture;                         // Attached Picture
        .TIT1,,    tit1:    Text_Information;                         // Content group description
        .TIT2,,    tit2:    Text_Information;                         // Title/Songname/Content description
        .TIT3,,    tit3:    Text_Information;                         // Subtitle/Description refinement
        .TPE1,,    tpe1:    Text_Information;                         // Lead artist/Lead performer/Soloist/Performing group
        .TPE2,,    tpe2:    Text_Information;                         // Band/Orchestra/Accompaniment
        .TPE3,,    tpe3:    Text_Information;                         // Conductor
        .TPE4,,    tpe4:    Text_Information;                         // Interpreted, remixed, or otherwise modified by
        .TOPE,,    tope:    Text_Information;                         // Original artist/performer
        .TEXT,,    text:    Text_Information;                         // Lyricist/Text writer
        .TOLY,,    toly:    Text_Information;                         // Original lyricist/text writer
        .TCOM,,    tcom:    Text_Information;                         // Composer
        .TMCL,,    tmcl:    Text_Information;                         // Musician credits list
        .TIPL,,    tipl:    Text_Information;                         // Involved people list
        .TENC,,    tenc:    Text_Information;                         // Encoded by
        .TBPM,,    tbpm:    Text_Information;                         // BPM
        .TLEN,,    tlen:    Text_Information;                         // Length
        .TKEY,,    tkey:    Text_Information;                         // Initial key
        .TLAN,,    tlan:    Text_Information;                         // Language
        .TCON,,    tcon:    Text_Information;                         // Content type
        .TFLT,,    tflt:    Text_Information;                         // File type
        .TMED,,    tmed:    Text_Information;                         // Media type
        .TMOO,,    tmoo:    Text_Information;                         // Mood
        .TCOP,,    tcop:    Text_Information;                         // Copyright message
        .TPRO,,    tpro:    Text_Information;                         // Produced notice
        .TPUB,,    tpub:    Text_Information;                         // Publisher
        .TOWN,,    town:    Text_Information;                         // File owner/licensee
        .TRSN,,    trsn:    Text_Information;                         // Internet radio station name
        .TRSO,,    trso:    Text_Information;                         // Internet radio station owner
        .TOFN,,    tofn:    Text_Information;                         // Original filename
        .TDLY,,    tdly:    Text_Information;                         // Playlist delay
        .TDEN,,    tden:    Text_Information;                         // Encoding time
        .TDOR,,    tdor:    Text_Information;                         // Original release time
        .TDRC,,    tdrc:    Text_Information;                         // Recording time
        .TDRL,,    tdrl:    Text_Information;                         // Release time
        .TDTG,,    tdtg:    Text_Information;                         // Tagging time
        .TSSE,,    tsse:    Text_Information;                         // Software/Hardware and settings used for encoding
        .TSOA,,    tsoa:    Text_Information;                         // Album sort order
        .TSOP,,    tsop:    Text_Information;                         // Performer sort order
        .TSOT,,    tsot:    Text_Information;                         // Title sort order
        .TRCK,,    trck:    Text_Information;                         // Track number/Position in set
        .TPOS,,    tpos:    Text_Information;                         // Part of a set
        .TSST,,    tsst:    Text_Information;                         // Set subtitle
        .TALB,,    talb:    Text_Information;                         // Album/movie/show title
        .TOAL,,    toal:    Text_Information;                         // Original album/movie/show title
        .TYER,,    tyer:    Text_Information;                         // Year
        .TSRC,,    tsrc:    Text_Information;                         // International Standard Recording Code
        .TCMP,,    tcmp:    Text_Information;                         // iTunes specific
        .TXXX,,    txxx:    User_Defined_Text_Information;            // User defined text information
        .WCOM,,    wcom:    Url_Link;                                 // Commercial information
        .WCOP,,    wcop:    Url_Link;                                 // Copyright/Legal information
        .WOAF,,    woaf:    Url_Link;                                 // Official audio file webpage
        .WOAR,,    woar:    Url_Link;                                 // Official artist/performer webpage
        .WOAS,,    woas:    Url_Link;                                 // Official audio source webpage
        .WORS,,    wors:    Url_Link;                                 // Official Internet radio station homepage
        .WPAY,,    wpay:    Url_Link;                                 // Payment
        .WPUB,,    wpub:    Url_Link;                                 // Publishers official webpage
        .WXXX,,    wxxx:    User_Defined_Url_Link;                    // User defined URL link
        .MCDI,,    mcdi:    Music_Cd_Identifier;                      // Music CD identifier
        .ETCO,,    etco:    Event_Timing_Codes;                       // Event timing codes
        .USLT,,    uslt:    Unsynchronized_Lyrics_Text_Transcription; // Unsynchronized lyrics text transcription
        .COMM,,    comm:    Comment;                                  // Comment
    };

    Unique_File_Identifier :: struct {
        owner_identifier: string;
        identifier:       [64]u8;
    }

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

    User_Defined_Text_Information :: struct {
        text_encoding: Text_Encoding;
        information:   string;
        value:         string;
    }

    Url_Link :: struct {
        url: string;
    }

    User_Defined_Url_Link :: struct {
        text_encoding: Text_Encoding;
        description:   string;
        url:           string;
    }

    Music_Cd_Identifier :: struct {
        cd_toc: [..]u8;
    }

    Event_Timing_Codes :: struct {
        header: Event_Timing_Codes_Header;
        events: [..]Event;

        Event_Timing_Codes_Header :: struct {
            time_stamp_format: Time_Stamp_Format;

            SPEC_BYTE_SIZE :: 1;
        }

        Event :: struct {
            type_of_event: Event_Type;
            time_stamp:    [4]u8;

            SPEC_BYTE_SIZE :: 5;
        }

        Event_Type :: enum u8 #specified {
            PADDING                         :: 0x00;
            END_OF_INITIAL_SILENCE          :: 0x01;
            INTRO_START                     :: 0x02;
            MAIN_PART_START                 :: 0x03;
            OUTRO_START                     :: 0x04;
            OUTRO_END                       :: 0x05;
            VERSE_START                     :: 0x06;
            REFRAIN_START                   :: 0x07;
            INTERLUDE_START                 :: 0x08;
            THEME_START                     :: 0x09;
            VARIATION_START                 :: 0x0A;
            KEY_CHANGE                      :: 0x0B;
            TIME_CHANGE                     :: 0x0C;
            MOMENTARY_UNWANTED_NOISE        :: 0x0D;
            SUSTAINED_NOISE                 :: 0x0E;
            SUSTAINED_NOISE_END             :: 0x0F;
            INTRO_END                       :: 0x10;
            MAIN_PART_END                   :: 0x11;
            VERSE_END                       :: 0x12;
            REFRAIN_END                     :: 0x13;
            THEME_END                       :: 0x14;
            PROFANITY                       :: 0x15;
            PROFANITY_END                   :: 0x16;
            NOT_PREDEFINED_0                :: 0xE0;
            NOT_PREDEFINED_1                :: 0xE1;
            NOT_PREDEFINED_2                :: 0xE2;
            NOT_PREDEFINED_3                :: 0xE3;
            NOT_PREDEFINED_4                :: 0xE4;
            NOT_PREDEFINED_5                :: 0xE5;
            NOT_PREDEFINED_6                :: 0xE6;
            NOT_PREDEFINED_7                :: 0xE7;
            NOT_PREDEFINED_8                :: 0xE8;
            NOT_PREDEFINED_9                :: 0xE9;
            NOT_PREDEFINED_10               :: 0xEA;
            NOT_PREDEFINED_11               :: 0xEB;
            NOT_PREDEFINED_12               :: 0xEC;
            NOT_PREDEFINED_13               :: 0xED;
            NOT_PREDEFINED_14               :: 0xEE;
            NOT_PREDEFINED_15               :: 0xEF;
            AUDIO_END_START_OF_SILENCE      :: 0xFD;
            AUDIO_FILE_ENDS                 :: 0xFE;
            ONE_MORE_BYTE_OF_EVENTS_FOLLOWS :: 0xFF;
        }

        Time_Stamp_Format :: enum u8 #specified {
            ABSOLUTE_TIME_MPEG_FRAMES  :: 0x01;
            ABSOLUTE_TIME_MILLISECONDS :: 0x02;
        }
    }

    Unsynchronized_Lyrics_Text_Transcription :: struct {
        text_encoding:      Text_Encoding;
        language:           string;
        content_descriptor: string;
        lyrics_text:        string;

        LANGUAGE_COUNT :: 3;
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
        UFID;
        APIC;
        TIT1;
        TIT2;
        TIT3;
        TPE1;
        TPE2;
        TPE3;
        TPE4;
        TOPE;
        TEXT;
        TOLY;
        TCOM;
        TMCL;
        TIPL;
        TENC;
        TBPM;
        TLEN;
        TKEY;
        TLAN;
        TCON;
        TFLT;
        TMED;
        TMOO;
        TCOP;
        TPRO;
        TPUB;
        TOWN;
        TRSN;
        TRSO;
        TOFN;
        TDLY;
        TDEN;
        TDOR;
        TDRC;
        TDRL;
        TDTG;
        TSSE;
        TSOA;
        TSOP;
        TSOT;
        TRCK;
        TPOS;
        TSST;
        TALB;
        TOAL;
        TYER;
        TSRC;
        TCMP;
        TXXX;
        WCOM;
        WCOP;
        WOAF;
        WOAR;
        WOAS;
        WORS;
        WPAY;
        WPUB;
        WXXX;
        MCDI;
        ETCO;
        USLT;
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

read_id3_tag :: (path: string) -> error: string, Tag {
    data, ok := read_entire_file(path);
    if !ok {
        return tprint("Failed to read file at %", path), .{};
    }
    defer free(data);

    error, tag := read_id3_tag(data.data);
    if error {
        return error, tag;
    }

    return "", tag;
}

read_id3_tag :: (data: *u8) -> error: string, Tag {
    tag: Tag = {
        allocator = {
            proc = flat_pool_allocator_proc,
            data = New(Flat_Pool),
        }
    };

    push_allocator(tag.allocator);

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

destroy_id3_tag :: (tag: Tag) {
    fini(tag.allocator.data);
    free(tag.allocator.data);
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

parse_ufid :: (data: *u8, size: u32) -> Frame.Unique_File_Identifier {
    ufid: Frame.Unique_File_Identifier;

    locator: u32;

    { // Owner Identifier
        null_terminator_position := find_null_terminator_position(data + locator, size - locator, 1);

        ufid.owner_identifier = alloc_string(null_terminator_position);
        memcpy(ufid.owner_identifier.data, data, ufid.owner_identifier.count);

        locator += cast(u32, ufid.owner_identifier.count);
        locator += size_of(u8);
    }

    { // Identifier
        memcpy(ufid.identifier.data, data + locator, size - locator);

        locator += size - locator;
    }

    return ufid;
}

parse_footer :: (data: *u8) -> Footer {
    footer: Footer;
    memcpy(*footer, data, size_of(Footer));

    return footer;
}

parse_padding :: (data: *u8, remaining_size: u32) -> Padding {
    padding: Padding;

    for 0..(remaining_size - 1) {
        if data[it] == 0x00 {
            padding.size += size_of(u8);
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
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.UFID];
                frame.body.kind = .UFID;
                frame.body.ufid = parse_ufid(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.APIC];
                frame.body.kind = .APIC;
                frame.body.apic = parse_apic(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TIT1];
                frame.body.kind = .TIT1;
                frame.body.tit1 = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TIT2];
                frame.body.kind = .TIT2;
                frame.body.tit2 = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TIT3];
                frame.body.kind = .TIT3;
                frame.body.tit3 = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TPE1];
                frame.body.kind = .TPE1;
                frame.body.tpe1 = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TPE2];
                frame.body.kind = .TPE2;
                frame.body.tpe2 = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TPE3];
                frame.body.kind = .TPE3;
                frame.body.tpe3 = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TPE4];
                frame.body.kind = .TPE4;
                frame.body.tpe4 = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TOPE];
                frame.body.kind = .TOPE;
                frame.body.tope = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TEXT];
                frame.body.kind = .TEXT;
                frame.body.text = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TOLY];
                frame.body.kind = .TOLY;
                frame.body.toly = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TCOM];
                frame.body.kind = .TCOM;
                frame.body.tcom = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TMCL];
                frame.body.kind = .TMCL;
                frame.body.tmcl = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TIPL];
                frame.body.kind = .TIPL;
                frame.body.tipl = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TENC];
                frame.body.kind = .TENC;
                frame.body.tenc = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TBPM];
                frame.body.kind = .TBPM;
                frame.body.tbpm = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TLEN];
                frame.body.kind = .TLEN;
                frame.body.tlen = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TKEY];
                frame.body.kind = .TKEY;
                frame.body.tkey = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TLAN];
                frame.body.kind = .TLAN;
                frame.body.tlan = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TCON];
                frame.body.kind = .TCON;
                frame.body.tcon = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TFLT];
                frame.body.kind = .TFLT;
                frame.body.tflt = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TMED];
                frame.body.kind = .TMED;
                frame.body.tmed = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TMOO];
                frame.body.kind = .TMOO;
                frame.body.tmoo = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TCOP];
                frame.body.kind = .TCOP;
                frame.body.tcop = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TPRO];
                frame.body.kind = .TPRO;
                frame.body.tpro = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TPUB];
                frame.body.kind = .TPUB;
                frame.body.tpub = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TOWN];
                frame.body.kind = .TOWN;
                frame.body.town = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TRSN];
                frame.body.kind = .TRSN;
                frame.body.trsn = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TRSO];
                frame.body.kind = .TRSO;
                frame.body.trso = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TOFN];
                frame.body.kind = .TOFN;
                frame.body.tofn = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TDLY];
                frame.body.kind = .TDLY;
                frame.body.tdly = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TDEN];
                frame.body.kind = .TDEN;
                frame.body.tden = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TDOR];
                frame.body.kind = .TDOR;
                frame.body.tdor = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TDRC];
                frame.body.kind = .TDRC;
                frame.body.tdrc = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TDRL];
                frame.body.kind = .TDRL;
                frame.body.tdrl = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TDTG];
                frame.body.kind = .TDTG;
                frame.body.tdtg = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TSSE];
                frame.body.kind = .TSSE;
                frame.body.tsse = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TSOA];
                frame.body.kind = .TSOA;
                frame.body.tsoa = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TSOP];
                frame.body.kind = .TSOP;
                frame.body.tsop = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TSOT];
                frame.body.kind = .TSOT;
                frame.body.tsot = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TRCK];
                frame.body.kind = .TRCK;
                frame.body.trck = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TPOS];
                frame.body.kind = .TPOS;
                frame.body.tpos = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TSST];
                frame.body.kind = .TSST;
                frame.body.tsst = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TALB];
                frame.body.kind = .TALB;
                frame.body.talb = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TOAL];
                frame.body.kind = .TOAL;
                frame.body.toal = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TYER];
                frame.body.kind = .TYER;
                frame.body.tyer = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TSRC];
                frame.body.kind = .TSRC;
                frame.body.tsrc = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TCMP];
                frame.body.kind = .TCMP;
                frame.body.tcmp = parse_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.TXXX];
                frame.body.kind = .TXXX;
                frame.body.txxx = parse_user_defined_text_information(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.WCOM];
                frame.body.kind = .WCOM;
                frame.body.wcom = parse_url_link(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.WCOP];
                frame.body.kind = .WCOP;
                frame.body.wcop = parse_url_link(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.WOAF];
                frame.body.kind = .WOAF;
                frame.body.woaf = parse_url_link(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.WOAR];
                frame.body.kind = .WOAR;
                frame.body.woar = parse_url_link(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.WOAS];
                frame.body.kind = .WOAS;
                frame.body.woas = parse_url_link(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.WORS];
                frame.body.kind = .WORS;
                frame.body.wors = parse_url_link(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.WPAY];
                frame.body.kind = .WPAY;
                frame.body.wpay = parse_url_link(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.WPUB];
                frame.body.kind = .WPUB;
                frame.body.wpub = parse_url_link(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.WXXX];
                frame.body.kind = .WXXX;
                frame.body.wxxx = parse_user_defined_url_link(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.MCDI];
                frame.body.kind = .MCDI;
                frame.body.mcdi = parse_music_cd_identifier(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.ETCO];
                frame.body.kind = .ETCO;
                frame.body.etco = parse_event_timing_codes(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.USLT];
                frame.body.kind = .USLT;
                frame.body.uslt = parse_unsynchronized_lyrics_text_transcription(offset_data, plain_size);
            case Frame.FRAME_ID_NAMES[Frame.Frame_Id.COMM];
                frame.body.kind = .COMM;
                frame.body.comm = parse_comment(offset_data, plain_size);
            case;
                log("Unhandled frame id: %\n", u8_array_to_string(frame.header.id), flags = .WARNING);
        }

        array_add(*frames, frame);

        offset += size_of(Frame_Header) + plain_size;
    }

    return offset, frames;
}

parse_unsynchronized_lyrics_text_transcription :: (data: *u8, size: u32) -> Frame.Unsynchronized_Lyrics_Text_Transcription {
    uslt: Frame.Unsynchronized_Lyrics_Text_Transcription;

    locator: u32;

    { // Text encoding
        uslt.text_encoding = cast(Text_Encoding, data.*);

        locator += size_of(Text_Encoding);
    }

    { // Language
        uslt.language = alloc_string(Frame.Unsynchronized_Lyrics_Text_Transcription.LANGUAGE_COUNT);
        memcpy(uslt.language.data, data + locator, uslt.language.count);

        locator += cast(u32, uslt.language.count);
    }

    char_size := get_char_size(uslt.text_encoding);
    bom_size  := get_bom_size(uslt.text_encoding);

    { // Content descriptor
        locator += bom_size;

        null_terminator_position := find_null_terminator_position(data + locator, size - locator, char_size);

        uslt.content_descriptor = alloc_string(null_terminator_position);
        memcpy(uslt.content_descriptor.data, data + locator, uslt.content_descriptor.count);

        locator += cast(u32, uslt.content_descriptor.count);
        locator += char_size;
    }

    { // Lyrics/Text
        locator += bom_size;

        null_terminator_position := find_null_terminator_position(data + locator, size - locator, char_size);

        uslt.lyrics_text = alloc_string(null_terminator_position);
        memcpy(uslt.lyrics_text.data, data + locator, uslt.lyrics_text.count);

        locator += cast(u32, uslt.lyrics_text.count);
        locator += char_size;
    }

    return uslt;
}

parse_event_timing_codes :: (data: *u8, size: u32) -> Frame.Event_Timing_Codes {
    etco: Frame.Event_Timing_Codes;

    locator: u32;

    { // Header
        memcpy(*etco.header, data, size_of(Frame.Event_Timing_Codes.Event_Timing_Codes_Header));
        locator += size_of(Frame.Event_Timing_Codes.Event_Timing_Codes_Header);
    }

    // Events
    while locator + size_of(Frame.Event_Timing_Codes.Event) < size {
        event: Frame.Event_Timing_Codes.Event;

        memcpy(*event, data + locator, size_of(Frame.Event_Timing_Codes.Event));

        locator += size_of(Frame.Event_Timing_Codes.Event);

        array_add(*etco.events, event);
    }

    return etco;
}

parse_music_cd_identifier :: (data: *u8, size: u32) -> Frame.Music_Cd_Identifier {
    mcdi: Frame.Music_Cd_Identifier;

    array_resize(*mcdi.cd_toc, size);
    memcpy(mcdi.cd_toc.data, data, size);

    return mcdi;
}

parse_user_defined_url_link :: (data: *u8, size: u32) -> Frame.User_Defined_Url_Link {
    wxxx: Frame.User_Defined_Url_Link;

    locator: u32;

    { // Text encoding
        wxxx.text_encoding = cast(Text_Encoding, data.*);

        locator += size_of(Text_Encoding);
    }

    char_size := get_char_size(wxxx.text_encoding);
    bom_size  := get_bom_size(wxxx.text_encoding);

    { // Description
        locator += bom_size;

        null_terminator_position := find_null_terminator_position(data + locator, size - locator, char_size);

        wxxx.description = alloc_string(null_terminator_position);
        memcpy(wxxx.description.data, data + locator, wxxx.description.count);

        locator += cast(u32, wxxx.description.count);
        locator += char_size;
    }

    { // URL
        null_terminator_position := find_null_terminator_position(data + locator, size - locator, size_of(u8));

        wxxx.url = alloc_string(null_terminator_position);
        memcpy(wxxx.url.data, data, wxxx.url.count);

        locator += cast(u32, wxxx.url.count);
        if null_terminator_position < (size - locator) {
            locator += size_of(u8);
        }
    }

    return wxxx;
}

parse_url_link :: (data: *u8, size: u32) -> Frame.Url_Link {
    url_link: Frame.Url_Link;

    locator: u32;

    { // URL
        null_terminator_position := find_null_terminator_position(data + locator, size - locator, size_of(u8));

        url_link.url = alloc_string(null_terminator_position);
        memcpy(url_link.url.data, data, url_link.url.count);

        locator += cast(u32, url_link.url.count);
        if null_terminator_position < (size - locator) {
            locator += size_of(u8);
        }
    }

    return url_link;
}

parse_user_defined_text_information :: (data: *u8, size: u32) -> Frame.User_Defined_Text_Information {
    txxx: Frame.User_Defined_Text_Information;

    locator: u32;

    { // Text Encoding
        txxx.text_encoding = cast(Text_Encoding, data.*);

        locator += size_of(Text_Encoding);
    }

    char_size := get_char_size(txxx.text_encoding);
    bom_size  := get_bom_size(txxx.text_encoding);

    { // Information
        locator += bom_size;

        null_terminator_position := find_null_terminator_position(data + locator, size - locator, char_size);

        txxx.information = alloc_string(null_terminator_position);
        memcpy(txxx.information.data, data + locator, txxx.information.count);

        locator += cast(u32, txxx.information.count);
        locator += char_size;
    }

    { // Value
        locator += bom_size;

        null_terminator_position := find_null_terminator_position(data + locator, size - locator, char_size);

        txxx.value = alloc_string(null_terminator_position);
        memcpy(txxx.value.data, data + locator, txxx.value.count);

        locator += cast(u32, txxx.value.count);
        locator += char_size;
    }

    return txxx;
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
#import "Flat_Pool";
#load "utils.jai";
