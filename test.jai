#import "Basic"()(MEMORY_DEBUGGER = true);
#import "Compiler";
ID3 :: #import,file "module.jai";

#run {
    set_build_options_dc({ do_output = false });

    defer report_memory_leaks();

    setup_formatting();

    log("Running tests...");

    test_sizes();
    test_file("/home/irving_wash/Music/Krallice/2009 - Dimensional Bleedthrough/05. Intraum.mp3");
    test_file("/home/irving_wash/Music/Krallice/2008 - Krallice/05. Energy Chasms.mp3");
    test_file("/home/irving_wash/Music/Leprous/2012 - Bilateral/02. Forced Entry.mp3");
    test_file("/home/irving_wash/Music/edhochuli/2015 - Dream Warriors/03. Chillin amongst the party.mp3");
    test_file("/home/irving_wash/Music/Real World Records/2021 - Portico Quartet - Portico Quartet/02. Ruins.mp3");

    log("All tested");
}

test_file :: (path: string) {
    log("Testing file %...", path);

    error, tag := ID3.read_id3_tag(path);
    assert(!error, error);
    defer ID3.destroy_id3_tag(tag);

    print("%\n", tag);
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
