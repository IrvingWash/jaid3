#import "Basic"()(MEMORY_DEBUGGER = true);
#import "Compiler";
ID3 :: #import,file "module.jai";

#run {
    set_build_options_dc({ do_output = false });

    defer report_memory_leaks();

    setup_formatting();

    log("Running tests...");

    test_sizes();
    test_file();

    log("All tested");
}

test_file :: () {
    log("Testing file...");

    error, tag := ID3.get_id3_tag("./test_assets/1-second-of-silence.mp3");

    assert(!error, error);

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
