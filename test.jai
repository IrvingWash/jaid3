#import "Basic"()(MEMORY_DEBUGGER = true);
#import "Compiler";
#import "String";
ID3 :: #import,file "module.jai";

#run {
    set_build_options_dc({ do_output = false });

    defer report_memory_leaks();

    setup_formatting();

    log("Running tests...\n\n");

    test_sizes();
    test_void_of_course();

    log("\nAll tested");
}

test_void_of_course :: () {
    log("Testing Orgone - Void of Course...");

    error, tag := ID3.read_tag("/home/irving_wash/Music/Orgone/2014 - The Joyless Parson/05. Void of Course.mp3");
    assert(!error, error);
    defer ID3.destroy_tag(tag);

    remaining_frame_count := 9;

    for frame: tag.frames {
        if frame.body.kind == {
            case .TIT2;
                expected := utf8_to_utf16("Void of Course");
                defer free(expected);
                actual   := frame.body.tit2.information;
                assert(
                    actual == expected,
                    "Expected TIT2 to be %, but got %",
                    expected,
                    actual,
                );

                remaining_frame_count -= 1;
            case .TPE1;
                expected := utf8_to_utf16("Orgone");
                defer free(expected);
                actual   := frame.body.tpe1.information;
                assert(
                    actual == expected,
                    "Expected TPE1 to be %, but got %",
                    expected,
                    actual,
                );

                remaining_frame_count -= 1;
            case .TRCK;
                expected := utf8_to_utf16("5");
                defer free(expected);
                actual   := frame.body.trck.information;
                assert(
                    actual == expected,
                    "Expected TRCK to be %, but got %",
                    expected,
                    actual,
                );

                remaining_frame_count -= 1;
            case .TALB;
                expected := utf8_to_utf16("The Joyless Parson");
                defer free(expected);
                actual   := frame.body.talb.information;
                assert(
                    actual == expected,
                    "Expected TALB to be %, but got %",
                    expected,
                    actual,
                );

                remaining_frame_count -= 1;
            case .TYER;
                expected := utf8_to_utf16("2014");
                defer free(expected);
                actual   := frame.body.tyer.information;
                assert(
                    actual == expected,
                    "Expected TYER to be %, but got %",
                    expected,
                    actual,
                );

                remaining_frame_count -= 1;
            case .TPE2;
                expected := utf8_to_utf16("Orgone");
                defer free(expected);
                actual   := frame.body.tpe2.information;
                assert(
                    actual == expected,
                    "Expected TPE2 to be %, but got %",
                    expected,
                    actual,
                );

                remaining_frame_count -= 1;
            case .COMM;
                expected_start := utf8_to_utf16("Visit");
                defer free(expected_start);
                expected_end   := utf8_to_utf16(".com");
                defer free(expected_end);
                actual         := frame.body.comm.the_actual_text;
                assert(
                    starts_with(actual, expected_start),
                    "Expected COMM to start with '%', but it's '%'",
                    expected_start,
                    actual,
                );
                assert(
                    ends_with(actual, expected_end),
                    "Expected COMM to end with '%', but it's '%'",
                    expected_end,
                    actual,
                );

                remaining_frame_count -= 1;
            case .USLT;
                expected_start := utf8_to_utf16("the brush");
                defer free(expected_start);
                expected_end   := utf8_to_utf16("the pains of growth.");
                defer free(expected_end);
                actual         := frame.body.uslt.lyrics_text;
                assert(
                    starts_with(actual, expected_start),
                    "Expected USLT to start with '%', but it's '%'",
                    expected_start,
                    actual,
                );
                assert(
                    ends_with(actual, expected_end),
                    "Expected USLT to end with '%', but it's '%'",
                    expected_end,
                    actual,
                );

                remaining_frame_count -= 1;
            case .APIC;
                remaining_frame_count -= 1;
        }
    }

    assert(remaining_frame_count == 0, "Expected to test all 9 frames, but % remain", remaining_frame_count);
}

test_sizes :: () {
    log("Testing sizes...");

    { // Header
        actual   := size_of(ID3.Header);
        expected := ID3.Header.SPEC_BYTE_SIZE;

        assert(actual == expected, "Header size is %, expect %", actual, expected);
    }

    { // Frame Header
        actual   := size_of(ID3.Frame_Header);
        expected := ID3.Frame_Header.SPEC_BYTE_SIZE;

        assert(actual == expected, "Frame_Header size is %, expect %", actual, expected);
    }

    { // Event Timing Codes Header
        actual := size_of(ID3.Frame.Event_Timing_Codes.Event_Timing_Codes_Header);
        expected := ID3.Frame.Event_Timing_Codes.Event_Timing_Codes_Header.SPEC_BYTE_SIZE;

        assert(actual == expected, "Event_Timing_Codes_Header size is wrong");
    }

    { // Event Timing Codes Event
        actual := size_of(ID3.Frame.Event_Timing_Codes.Event);
        expected := ID3.Frame.Event_Timing_Codes.Event.SPEC_BYTE_SIZE;

        assert(actual == expected, "Event_Timing_Codes.Event size is wrong");
    }

    { // Footer
        actual   := size_of(ID3.Footer);
        expected := ID3.Footer.SPEC_BYTE_SIZE;

        assert(actual == expected, "Footer size is %, expect %", actual, expected);
    }
}

setup_formatting :: () {
    print_style := *context.print_style;

    print_style.default_format_struct.draw_type_name = true;
    print_style.default_format_struct.use_long_form_if_more_than_this_many_members = 0;
    print_style.default_format_struct.use_newlines_if_long_form = true;
}

// This is stupid
utf8_to_utf16 :: (utf8: string) -> string {
    utf16: [..]u8;

    for char: utf8 {
        array_add(*utf16, char, "\0");
    }

    return cast(string, utf16);
}
