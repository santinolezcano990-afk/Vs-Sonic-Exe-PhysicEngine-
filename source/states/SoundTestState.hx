package states;

import flixel.FlxG;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import backend.Paths;
import backend.MusicBeatState;
import states.MainMenuState;

class SoundTestState extends MusicBeatState {
    var titleText:FlxText;
    var backBtn:FlxText;

    public function new() {
        super();
    }

    override function create() {
        Paths.clearStoredMemory();
        Paths.clearUnusedMemory();

        FlxG.camera.bgColor = 0xFF000000;

        titleText = new FlxText(0, 320, FlxG.width, "SOUND TEST\n(PROXIMAMENTE)", 36);
        titleText.setFormat(Paths.font("vcr.ttf"), 36, FlxColor.WHITE, CENTER);
        add(titleText);

        backBtn = new FlxText(20, 15, 160, "< BACK", 28);
        backBtn.setFormat(Paths.font("vcr.ttf"), 28, FlxColor.WHITE, LEFT);
        add(backBtn);

        addTouchPad("NONE", "B");

        super.create();
    }

    override function update(elapsed:Float) {
        if (controls.BACK || touchPad.buttonB.justPressed || (FlxG.mouse.justPressed && FlxG.mouse.overlaps(backBtn))) {
            FlxG.sound.play(Paths.sound('cancelMenu'));
            MusicBeatState.switchState(new MainMenuState());
        }

        super.update(elapsed);
    }

    override function destroy() {
        Paths.clearUnusedMemory();
        super.destroy();
    }
}
