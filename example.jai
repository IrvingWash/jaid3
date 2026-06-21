#import "Basic"()(MEMORY_DEBUGGER = true);
ID3 :: #import,file "module.jai";

main :: () {
    defer report_memory_leaks();

    setup_formatting();

    error, tag := ID3.get_id3_tag("./test_assets/1-second-of-silence.mp3");
    assert(!error, error);
    // defer ID3.destroy_id3_tag(tag);

    print("%\n", tag);
}

setup_formatting :: () {
    print_style := *context.print_style;

    print_style.default_format_struct.draw_type_name = true;
    print_style.default_format_struct.use_long_form_if_more_than_this_many_members = 0;
    print_style.default_format_struct.use_newlines_if_long_form = true;
}
