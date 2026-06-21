#import "Basic";
ID3 :: #import,file "module.jai";

main :: () {
    error, tag := ID3.read_tag("./test_assets/1-second-of-silence.mp3");
    assert(!error, error);
    defer ID3.destroy_tag(tag);

    for frame: tag.frames {
        if frame.body.kind == {
            case .TIT2;
                print("Title: %\n", frame.body.tit2.information);
            case .TPE1;
                print("Artist: %\n", frame.body.tpe1.information);
            case .TALB;
                print("Album: %\n", frame.body.talb.information);
            case .APIC;
                print("Embedded picture type: %\n", frame.body.apic.picture_type);
        };
    }
}
