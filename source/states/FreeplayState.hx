package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.addons.display.FlxBackdrop;
import flixel.effects.FlxFlicker;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.math.FlxMath;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.util.FlxAxes;
import backend.Paths;
import backend.MusicBeatState;
import backend.Song;
import backend.Highscore;
import backend.LoadingState;
import states.MainMenuState;
import states.PlayState;

class FreeplayState extends MusicBeatState {
    static var curChar:Int = 0;
    static var curSong:Int = 0;
    var inSongs:Bool = false;
    var confirming:Bool = false;

    var charList:Array<Dynamic> = [
        {
            name: 'LORD X',
            songs: [
                { song: 'Cycles', portrait: 'lordx' }
            ]
        },
        {
            name: 'MAJIN',
            songs: [
                { song: 'Endless', portrait: 'majin' }
            ]
        },
        {
            name: 'SUNKY',
            songs: [
                { song: 'Milk', portrait: 'sunky' }
            ]
        },
        {
            name: 'SANIC',
            songs: [
                { song: 'Too Fest', portrait: 'sanic' }
            ]
        },
        {
            name: 'TAILS DOLL',
            songs: [
                { song: 'Sunshine', portrait: 'tailsdoll' },
                { song: 'Soulless', portrait: 'soulless' }
            ]
        },
        {
            name: 'FLEETWAY',
            songs: [
                { song: 'Chaos', portrait: 'fleetway' }
            ]
        },
        {
            name: 'EXE',
            songs: [
                { song: 'Faker',     portrait: 'faker' },
                { song: 'Black Sun', portrait: 'blacksun' },
                { song: 'Godspeed',  portrait: 'godspeed' }
            ]
        },
        {
            name: 'XTERION',
            songs: [
                { song: 'Substantial', portrait: 'xterion' },
                { song: 'Digitalized', portrait: 'digitalized' }
            ]
        },
        {
            name: 'STARVED',
            songs: [
                { song: 'Prey',            portrait: 'starved' },
                { song: 'Fight or Flight', portrait: 'fightorflight' }
            ]
        },
        {
            name: 'FATAL ERROR',
            songs: [
                { song: 'Fatality', portrait: 'fatalerror' }
            ]
        },
        {
            name: 'NEEDLEMOUSE',
            songs: [
                { song: 'Round-A-Bout', portrait: 'needlemouse' }
            ]
        },
        {
            name: 'REQUITAL',
            songs: [
                { song: 'Forestall Desire', portrait: 'requital' },
                { song: 'Deception',        portrait: 'deception' }
            ]
        },
        {
            name: 'CURSE',
            songs: [
                { song: 'Malediction', portrait: 'curse' }
            ]
        },
        {
            name: 'HOG',
            songs: [
                { song: 'Hedge',        portrait: 'hog' },
                { song: 'Manual Blast', portrait: 'scorched' }
            ]
        },
        {
            name: 'COLDSTEEL',
            songs: [
                { song: 'Personel', portrait: 'coldsteel' }
            ]
        }
    ];

    var bgLeft:FlxSprite;
    var bgRight:FlxSprite;
    var sidebar:FlxBackdrop;
    var charTitle:FlxText;
    var scoreText:FlxText;
    var modeHint:FlxText;
    var backBtn:FlxText;

    var grpPortraits:FlxTypedGroup<FlxSprite>;
    var grpFrames:FlxTypedGroup<FlxSprite>;
    var grpSongs:FlxTypedGroup<FlxText>;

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

        // 1. Fondo dividido con abertura de 3 píxeles negros en medio de los marcos
        bgLeft = new FlxSprite(-996, 0).loadGraphic(Paths.image('menus/freeplay/backgroundlool'));
        bgLeft.setGraphicSize(1280, 720);
        bgLeft.updateHitbox();
        bgLeft.antialiasing = false;
        add(bgLeft);

        bgRight = new FlxSprite(287, 0).loadGraphic(Paths.image('menus/freeplay/backgroundlool'));
        bgRight.setGraphicSize(1280, 720);
        bgRight.updateHitbox();
        bgRight.antialiasing = false;
        add(bgRight);

        // 2. Marcos y portraits (cargados bajo demanda para ahorrar RAM)
        grpPortraits = new FlxTypedGroup<FlxSprite>();
        add(grpPortraits);

        grpFrames = new FlxTypedGroup<FlxSprite>();
        add(grpFrames);

        for (i in 0...charList.length) {
            var pSpr:FlxSprite = new FlxSprite(-150, 0);
            pSpr.makeGraphic(845, 475, 0x00000000);
            pSpr.ID = i;
            pSpr.antialiasing = false;
            grpPortraits.add(pSpr);

            var fSpr:FlxSprite = new FlxSprite(-150, 0).loadGraphic(Paths.image('menus/freeplay/FreeBox'));
            fSpr.scale.set(0.66, 0.66);
            fSpr.updateHitbox();
            fSpr.ID = i;
            fSpr.antialiasing = false;
            grpFrames.add(fSpr);
        }

        // 3. Sidebar alejada a la derecha para no tapar los marcos
        sidebar = new FlxBackdrop(Paths.image('menus/freeplay/sidebar'), FlxAxes.Y);
        sidebar.x = 75;
        sidebar.velocity.set(0, -60);
        sidebar.antialiasing = false;
        add(sidebar);

        // 4. Botón táctil para salir arriba a la izquierda
        backBtn = new FlxText(20, 15, 160, "< BACK", 28);
        backBtn.setFormat(Paths.font("vcr.ttf"), 28, FlxColor.WHITE, LEFT);
        add(backBtn);

        // 5. Nombre del personaje arriba
        charTitle = new FlxText(490, 38, 750, "", 40);
        charTitle.setFormat(Paths.font("sonic-cd-menu-font.ttf"), 36, FlxColor.WHITE, LEFT);
        add(charTitle);

        // 6. Grupo de canciones en la barra negra derecha
        grpSongs = new FlxTypedGroup<FlxText>();
        add(grpSongs);

        // 7. Puntaje e indicador abajo a la derecha
        scoreText = new FlxText(660, 640, 590, "", 22);
        scoreText.setFormat(Paths.font("vcr.ttf"), 22, FlxColor.WHITE, RIGHT);
        add(scoreText);

        modeHint = new FlxText(660, 670, 590, "TOCA EL MARCO PARA VER CANCIONES", 18);
        modeHint.setFormat(Paths.font("vcr.ttf"), 18, 0xFFBBBBBB, RIGHT);
        add(modeHint);

        changeChar(0);

        addTouchPad("NONE", "B");

        super.create();
    }
    function cargarPortrait(spr:FlxSprite, portraitName:String) {
        var imgPath = Paths.image('menus/freeplay/portraits/' + portraitName);
        if (imgPath != null) {
            spr.loadGraphic(imgPath);
        } else {
            spr.makeGraphic(1280, 720, 0x00000000);
        }
        spr.scale.set(0.66, 0.66);
        spr.updateHitbox();
    }

    override function update(elapsed:Float) {
        var lerpVal:Float = Math.min(1, Math.max(0, elapsed * 10));
        for (i in 0...charList.length) {
            var targetY:Float = 120 + ((i - curChar) * 385);
            var pSpr = grpPortraits.members[i];
            var fSpr = grpFrames.members[i];

            pSpr.y = FlxMath.lerp(pSpr.y, targetY, lerpVal);
            fSpr.y = FlxMath.lerp(fSpr.y, targetY, lerpVal);

            var targetAlpha:Float = (i == curChar) ? 1.0 : 0.4;
            pSpr.alpha = FlxMath.lerp(pSpr.alpha, targetAlpha, lerpVal);
            fSpr.alpha = FlxMath.lerp(fSpr.alpha, targetAlpha, lerpVal);
        }

        if (confirming) {
            super.update(elapsed);
            return;
        }

        if ((FlxG.mouse.justPressed && FlxG.mouse.overlaps(backBtn)) || touchPad.buttonB.justPressed) {
            FlxG.sound.play(Paths.sound('cancelMenu'));
            MusicBeatState.switchState(new MainMenuState());
            super.update(elapsed);
            return;
        }

        if (!inSongs) {
            if (controls.UI_UP_P) changeChar(-1);
            if (controls.UI_DOWN_P) changeChar(1);

            if (controls.ACCEPT) {
                entrarACanciones();
            }

            if (controls.BACK) {
                FlxG.sound.play(Paths.sound('cancelMenu'));
                MusicBeatState.switchState(new MainMenuState());
            }

            if (FlxG.mouse.justPressed) {
                if (FlxG.mouse.x < 500) {
                    for (i in 0...grpFrames.members.length) {
                        var boxCenterY:Float = grpFrames.members[i].y + 235;
                        if (Math.abs(FlxG.mouse.y - boxCenterY) < 165) {
                            if (curChar == i) {
                                entrarACanciones();
                            } else {
                                curChar = i;
                                FlxG.sound.play(Paths.sound('scrollMenu'));
                                changeChar(0);
                            }
                            break;
                        }
                    }
                } else {
                    entrarACanciones();
                }
            }
        } else {
            if (controls.UI_UP_P) changeSong(-1);
            if (controls.UI_DOWN_P) changeSong(1);

            if (controls.ACCEPT) {
                confirmarCancion();
            }

            if (controls.BACK) {
                salirDeCanciones();
            }

            if (FlxG.mouse.justPressed) {
                if (FlxG.mouse.x < 500) {
                    salirDeCanciones();
                } else {
                    for (i in 0...grpSongs.members.length) {
                        var txt = grpSongs.members[i];
                        if (FlxG.mouse.overlaps(txt)) {
                            if (curSong == i) {
                                confirmarCancion();
                            } else {
                                curSong = i;
                                FlxG.sound.play(Paths.sound('scrollMenu'));
                                changeSong(0);
                            }
                            break;
                        }
                    }
                }
            }
        }

        super.update(elapsed);
    }

    function entrarACanciones() {
        inSongs = true;
        curSong = 0;
        FlxG.sound.play(Paths.sound('scrollMenu'));
        modeHint.text = "TOCA CANCION PARA JUGAR / TOCA MARCO PARA VOLVER";
        changeSong(0);
    }

    function salirDeCanciones() {
        inSongs = false;
        FlxG.sound.play(Paths.sound('cancelMenu'));
        modeHint.text = "TOCA EL MARCO PARA VER CANCIONES";
        for (i in 0...grpSongs.members.length) {
            grpSongs.members[i].color = 0xFF888888;
            grpSongs.members[i].alpha = 0.55;
        }
        cargarPortrait(grpPortraits.members[curChar], charList[curChar].songs[0].portrait);
    }

    function changeChar(change:Int = 0) {
        if (change != 0) {
            FlxG.sound.play(Paths.sound('scrollMenu'));
        }

        curChar += change;
        if (curChar >= charList.length) curChar = 0;
        if (curChar < 0) curChar = charList.length - 1;

        curSong = 0;
        var currentData = charList[curChar];
        charTitle.text = currentData.name;

        var prevIdx:Int = (curChar - 1 < 0) ? charList.length - 1 : curChar - 1;
        var nextIdx:Int = (curChar + 1 >= charList.length) ? 0 : curChar + 1;

        for (i in 0...charList.length) {
            if (i == curChar || i == prevIdx || i == nextIdx) {
                cargarPortrait(grpPortraits.members[i], charList[i].songs[0].portrait);
            } else {
                grpPortraits.members[i].makeGraphic(845, 475, 0x00000000);
            }
        }
        Paths.clearUnusedMemory();

        grpSongs.clear();
        var songsArray:Array<Dynamic> = currentData.songs;

        for (i in 0...songsArray.length) {
            var sText:FlxText = new FlxText(670, 310 + (i * 65), 580, songsArray[i].song.toUpperCase(), 34);
            sText.setFormat(Paths.font("sonic-cd-menu-font.ttf"), 32, 0xFF888888, CENTER);
            sText.alpha = 0.55;
            sText.ID = i;
            grpSongs.add(sText);
        }

        var firstSongName:String = songsArray[0].song;
        scoreText.text = "HIGHSCORE: " + Highscore.getScore(firstSongName, 1);
    }

    function changeSong(change:Int = 0) {
        var songsArray:Array<Dynamic> = charList[curChar].songs;
        if (songsArray.length == 0) return;

        if (change != 0) {
            FlxG.sound.play(Paths.sound('scrollMenu'));
        }

        curSong += change;
        if (curSong >= songsArray.length) curSong = 0;
        if (curSong < 0) curSong = songsArray.length - 1;

        for (i in 0...grpSongs.members.length) {
            var txt = grpSongs.members[i];
            if (i == curSong) {
                txt.color = FlxColor.WHITE;
                txt.alpha = 1.0;
            } else {
                txt.color = 0xFF777777;
                txt.alpha = 0.5;
            }
        }

        var songData = songsArray[curSong];
        cargarPortrait(grpPortraits.members[curChar], songData.portrait);
        scoreText.text = "HIGHSCORE: " + Highscore.getScore(songData.song, 1);
    }

    function confirmarCancion() {
        var songsArray:Array<Dynamic> = charList[curChar].songs;
        if (songsArray.length == 0) return;

        confirming = true;
        FlxG.sound.play(Paths.sound('confirmMenu'));

        var selectedText:FlxText = grpSongs.members[curSong];
        var rawName:String = songsArray[curSong].song;

        selectedText.color = 0xFFFFFF00;
        FlxFlicker.flicker(selectedText, 1.0, 0.06, true, false, function(flick:FlxFlicker) {
            bgLeft.destroy();
            bgRight.destroy();
            sidebar.destroy();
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
