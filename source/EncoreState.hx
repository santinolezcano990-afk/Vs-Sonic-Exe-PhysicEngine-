package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.effects.FlxFlicker;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.math.FlxMath;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import backend.Paths;
import backend.MusicBeatState;
import backend.Song;
import backend.Highscore;
import backend.LoadingState;
import states.MainMenuState;
import states.PlayState;

class EncoreState extends MusicBeatState {
    static var curSelected:Int = 0;
    var confirming:Bool = false;

    var encoreSongs:Array<Dynamic> = [
        { song: 'Too Slow Encore',       display: 'TOO SLOW\nENCORE',       portrait: 'tooslow',       posX: 40 },
        { song: 'You Cant Run Encore',   display: 'YOU CANT RUN\nENCORE',   portrait: 'youcantrun',    posX: 450 },
        { song: 'Triple Trouble Encore', display: 'TRIPLE TROUBLE\nENCORE', portrait: 'tripletrouble', posX: 860 }
    ];

    var bg:FlxSprite;
    var charTitle:FlxText;
    var backBtn:FlxText;

    var grpPortraits:FlxTypedGroup<FlxSprite>;
    var grpFrames:FlxTypedGroup<FlxSprite>;
    var grpSongTexts:FlxTypedGroup<FlxText>;
    var grpScores:FlxTypedGroup<FlxText>;

    public function new() {
        super();
    }

    override function create() {
        Paths.clearStoredMemory();
        Paths.clearUnusedMemory();

        persistentUpdate = true;
        PlayState.isStoryMode = false;

        FlxG.camera.bgColor = 0xFF000000;

        if (FlxG.sound.music == null || !FlxG.sound.music.playing) {
            FlxG.sound.playMusic(Paths.music('freakyMenu'), 0.7);
        } else {
            FlxG.sound.music.volume = 0.7;
        }

        bg = new FlxSprite(0, 0).loadGraphic(Paths.image('menus/freeplay/backgroundlool'));
        bg.setGraphicSize(1280, 720);
        bg.updateHitbox();
        bg.antialiasing = false;
        add(bg);

        charTitle = new FlxText(0, 35, FlxG.width, "XENOPHANES", 42);
        charTitle.setFormat(Paths.font("vcr.ttf"), 42, FlxColor.WHITE, CENTER);
        add(charTitle);

        backBtn = new FlxText(20, 15, 160, "< BACK", 28);
        backBtn.setFormat(Paths.font("vcr.ttf"), 28, FlxColor.WHITE, LEFT);
        add(backBtn);

        grpPortraits = new FlxTypedGroup<FlxSprite>();
        add(grpPortraits);

        grpFrames = new FlxTypedGroup<FlxSprite>();
        add(grpFrames);

        grpSongTexts = new FlxTypedGroup<FlxText>();
        add(grpSongTexts);

        grpScores = new FlxTypedGroup<FlxText>();
        add(grpScores);

        for (i in 0...encoreSongs.length) {
            var posX:Float = encoreSongs[i].posX;

            var pSpr:FlxSprite = new FlxSprite(posX, 120);
            var imgPath = Paths.image('menus/encore/portraits/' + encoreSongs[i].portrait);
            if (imgPath != null) {
                pSpr.loadGraphic(imgPath);
            } else {
                pSpr.makeGraphic(380, 360, 0xFF000000);
            }
            pSpr.setGraphicSize(380, 360);
            pSpr.updateHitbox();
            pSpr.ID = i;
            pSpr.antialiasing = false;
            grpPortraits.add(pSpr);

            var fSpr:FlxSprite = new FlxSprite(posX, 120).loadGraphic(Paths.image('menus/freeplay/FreeBox'));
            fSpr.setGraphicSize(710, 535);
            fSpr.updateHitbox();
            fSpr.x = pSpr.x + (pSpr.width - fSpr.width) / 2;
            fSpr.y = pSpr.y + (pSpr.height - fSpr.height) / 2;
            fSpr.ID = i;
            fSpr.antialiasing = false;
            grpFrames.add(fSpr);

            var sTxt:FlxText = new FlxText(posX - 10, 500, 400, encoreSongs[i].display, 24);
            sTxt.setFormat(Paths.font("vcr.ttf"), 24, FlxColor.WHITE, CENTER);
            sTxt.ID = i;
            grpSongTexts.add(sTxt);

            var bestScore:Int = Highscore.getScore(encoreSongs[i].song, 1);
            var scTxt:FlxText = new FlxText(posX - 10, 580, 400, "HIGHSCORE: " + bestScore, 20);
            scTxt.setFormat(Paths.font("vcr.ttf"), 20, 0xFFCCCCCC, CENTER);
            scTxt.ID = i;
            grpScores.add(scTxt);
        }

        changeSelection(0);

        addTouchPad("NONE", "B");

        super.create();
    }

    override function update(elapsed:Float) {
        var lerpVal:Float = Math.min(1, Math.max(0, elapsed * 10));

        for (i in 0...encoreSongs.length) {
            var isSelected:Bool = (i == curSelected);
            var targetAlpha:Float = isSelected ? 1.0 : 0.45;
            var targetY:Float = isSelected ? 110 : 125;

            var pSpr = grpPortraits.members[i];
            var fSpr = grpFrames.members[i];
            var sTxt = grpSongTexts.members[i];
            var scTxt = grpScores.members[i];

            pSpr.alpha = FlxMath.lerp(pSpr.alpha, targetAlpha, lerpVal);
            fSpr.alpha = FlxMath.lerp(fSpr.alpha, targetAlpha, lerpVal);
            sTxt.alpha = FlxMath.lerp(sTxt.alpha, targetAlpha, lerpVal);
            scTxt.alpha = FlxMath.lerp(scTxt.alpha, targetAlpha, lerpVal);

            pSpr.y = FlxMath.lerp(pSpr.y, targetY, lerpVal);
            fSpr.y = pSpr.y + (pSpr.height - fSpr.height) / 2;
        }

        if (confirming) {
            super.update(elapsed);
            return;
        }

        if (controls.UI_LEFT_P) changeSelection(-1);
        if (controls.UI_RIGHT_P) changeSelection(1);

        if (controls.BACK || touchPad.buttonB.justPressed) {
            FlxG.sound.play(Paths.sound('cancelMenu'));
            MusicBeatState.switchState(new MainMenuState());
            super.update(elapsed);
            return;
        }

        if (controls.ACCEPT) {
            confirmarCancion();
        }

        if (FlxG.mouse.justPressed) {
            if (FlxG.mouse.overlaps(backBtn)) {
                FlxG.sound.play(Paths.sound('cancelMenu'));
                MusicBeatState.switchState(new MainMenuState());
                super.update(elapsed);
                return;
            }

            for (i in 0...grpPortraits.members.length) {
                var portrait = grpPortraits.members[i];
                var text = grpSongTexts.members[i];
                if (FlxG.mouse.overlaps(portrait) || FlxG.mouse.overlaps(text)) {
                    if (curSelected == i) {
                        confirmarCancion();
                    } else {
                        curSelected = i;
                        FlxG.sound.play(Paths.sound('scrollMenu'));
                        changeSelection(0);
                    }
                    break;
                }
            }
        }

        super.update(elapsed);
    }

    function changeSelection(change:Int = 0) {
        if (change != 0) {
            FlxG.sound.play(Paths.sound('scrollMenu'));
        }

        curSelected += change;
        if (curSelected >= encoreSongs.length) curSelected = 0;
        if (curSelected < 0) curSelected = encoreSongs.length - 1;

        for (i in 0...encoreSongs.length) {
            var sTxt = grpSongTexts.members[i];
            var scTxt = grpScores.members[i];

            if (i == curSelected) {
                sTxt.color = FlxColor.WHITE;
                scTxt.color = FlxColor.WHITE;
            } else {
                sTxt.color = 0xFF888888;
                scTxt.color = 0xFF888888;
            }
        }
    }

    function confirmarCancion() {
        confirming = true;
        FlxG.sound.play(Paths.sound('confirmMenu'));

        var selectedText:FlxText = grpSongTexts.members[curSelected];
        var selectedFrame:FlxSprite = grpFrames.members[curSelected];
        var rawName:String = encoreSongs[curSelected].song;

        selectedText.color = 0xFFFFFF00;
        FlxFlicker.flicker(selectedFrame, 1.0, 0.06, true, false);
        FlxFlicker.flicker(selectedText, 1.0, 0.06, true, false, function(flick:FlxFlicker) {
            bg.destroy();
            grpPortraits.clear();
            grpFrames.clear();
            Paths.clearUnusedMemory();

            var songLowercase:String = Paths.formatToSongPath(rawName);
            var poop:String = Highscore.formatSong(songLowercase, 1);

            PlayState.SONG = Song.loadFromJson(poop, songLowercase);
            PlayState.isStoryMode = false;
            PlayState.storyDifficulty = 1;

            if (FlxG.sound.music != null) FlxG.sound.music.volume = 0;
            LoadingState.loadAndSwitchState(new PlayState());
        });
    }

    override function destroy() {
        Paths.clearUnusedMemory();
        super.destroy();
    }
}
