package states;

import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.effects.FlxFlicker;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.math.FlxMath;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import backend.Paths;
import backend.MusicBeatState;
import states.TitleState;
import states.StoryMenuState;
import states.FreeplayState;
import options.OptionsState;

// Asegúrate de crear estos archivos en source/states/ antes de compilar:
import states.EncoreState;
import states.SoundTestState;
import states.ExtrasState;

class MainMenuState extends MusicBeatState {
    public static var curSelected:Int = 0;
    var selectedSomethin:Bool = false;

    var encoreLocked:Bool = false;
    var soundTestLocked:Bool = true;

    var bg:FlxSprite;
    var menuItems:FlxTypedGroup<FlxSprite>;
    var camFollow:FlxObject;
    var camFollowPos:FlxObject;

    var menuConfig:Array<Dynamic> = [
        { id: 'story_mode', asset: 'FNF_main_menu_assets', idle: 'story_mode basic',          white: 'story_mode white' },
        { id: 'freeplay',   asset: 'menu_freeplay',        idle: 'freeplay basic instance 1', white: 'freeplay white instance 1' },
        { id: 'encore',     asset: 'menu_encore',          idle: 'encore basic instance 1',   white: 'encore white instance 1', locked: 'encore locked instance 1' },
        { id: 'sound_test', asset: 'menu_sound_test',      idle: 'sound_test basic',          white: 'sound_test white',        locked: 'sound_test locked' },
        { id: 'options',    asset: 'menu_options',         idle: 'options basic instance 1',  white: 'options white instance 1' },
        { id: 'extras',     asset: 'menu_extras',          idle: 'extras basic instance 1',   white: 'extras white instance 1' }
    ];

    public function new() {
        super();
    }

    override function create() {
        Paths.clearStoredMemory();
        Paths.clearUnusedMemory();

        persistentUpdate = persistentDraw = true;

        // Asegura que la música del menú suene correctamente al entrar
        if (FlxG.sound.music == null || !FlxG.sound.music.playing) {
            FlxG.sound.playMusic(Paths.music('freakyMenu'), 0.7);
        } else if (FlxG.sound.music.volume == 0) {
            FlxG.sound.music.volume = 0.7;
        }

        bg = new FlxSprite(0, 0);
        bg.frames = Paths.getSparrowAtlas('menus/Main_Menu_Spritesheet_Animation');
        bg.animation.addByPrefix('idle', 'BG instance 1', 24, true);
        bg.animation.play('idle');
        bg.scale.set(1, 1);
        bg.updateHitbox();
        bg.scrollFactor.set(0, 0);
        bg.antialiasing = false;
        add(bg);

        camFollow = new FlxObject(640, 360, 1, 1);
        camFollowPos = new FlxObject(640, 360, 1, 1);
        add(camFollow);
        add(camFollowPos);

        menuItems = new FlxTypedGroup<FlxSprite>();
        add(menuItems);

        for (i in 0...menuConfig.length) {
            var data = menuConfig[i];
            var posX:Float = 615 + (i * 50);
            var posY:Float = 45 + (i * 105);

            var menuItem:FlxSprite = new FlxSprite(posX, posY);
            menuItem.frames = Paths.getSparrowAtlas('mainmenu/' + data.asset);
            menuItem.animation.addByPrefix('idle', data.idle, 24, true);
            menuItem.animation.addByPrefix('selected', data.white, 24, true);

            if (data.locked != null) {
                menuItem.animation.addByPrefix('locked', data.locked, 24, true);
            }

            menuItem.animation.play('idle');
            menuItem.ID = i;
            menuItem.scrollFactor.set(0, 0.1);
            menuItem.antialiasing = false;
            menuItem.updateHitbox();
            menuItems.add(menuItem);
        }

        FlxG.camera.follow(camFollowPos, null, 1);
        changeItem(0);

        // Botón B en pantalla para volver en Android (además de poder tocar las opciones directamente)
        addTouchPad("NONE", "B");

        super.create();
    }

    override function update(elapsed:Float) {
        if (FlxG.sound.music != null && FlxG.sound.music.volume < 0.8) {
            FlxG.sound.music.volume += 0.5 * FlxG.elapsed;
        }

        var lerpVal:Float = Math.min(1, Math.max(0, elapsed * 7.5));
        camFollowPos.setPosition(
            FlxMath.lerp(camFollowPos.x, camFollow.x, lerpVal),
            FlxMath.lerp(camFollowPos.y, camFollow.y, lerpVal)
        );

        if (!selectedSomethin) {
            if (controls.UI_UP_P) {
                changeItem(-1);
            }

            if (controls.UI_DOWN_P) {
                changeItem(1);
            }

            if (controls.BACK || touchPad.buttonB.justPressed) {
                selectedSomethin = true;
                FlxG.sound.play(Paths.sound('cancelMenu'));
                MusicBeatState.switchState(new TitleState());
            }

            if (controls.ACCEPT) {
                confirmarSeleccion();
            }

            // Soporte táctil directo sobre los sprites del menú
            if (FlxG.mouse.justPressed) {
                menuItems.forEach(function(spr:FlxSprite) {
                    if (FlxG.mouse.overlaps(spr)) {
                        if (curSelected == spr.ID) {
                            confirmarSeleccion();
                        } else {
                            curSelected = spr.ID;
                            FlxG.sound.play(Paths.sound('scrollMenu'));
                            changeItem(0);
                        }
                    }
                });
            }
        }

        super.update(elapsed);
    }

    function isItemLocked(id:String):Bool {
        if (id == 'encore' && encoreLocked) return true;
        if (id == 'sound_test' && soundTestLocked) return true;
        return false;
    }

    function changeItem(huh:Int = 0) {
        if (huh != 0) {
            FlxG.sound.play(Paths.sound('scrollMenu'));
        }

        curSelected += huh;

        if (curSelected >= menuItems.length)
            curSelected = 0;
        if (curSelected < 0)
            curSelected = menuItems.length - 1;

        menuItems.forEach(function(spr:FlxSprite) {
            var locked:Bool = isItemLocked(menuConfig[spr.ID].id);

            if (locked) {
                spr.animation.play('locked');
            } else {
                spr.animation.play('idle');
            }
            spr.updateHitbox();

            if (spr.ID == curSelected) {
                if (!locked) {
                    spr.animation.play('selected');
                    spr.centerOffsets();
                }
                var add:Float = menuItems.length * 8;
                camFollow.setPosition(640, spr.getGraphicMidpoint().y - add);
            }
        });
    }

    function confirmarSeleccion() {
        var daChoice:String = menuConfig[curSelected].id;

        if (isItemLocked(daChoice)) {
            FlxG.sound.play(Paths.sound('cancelMenu'));
            return;
        }

        selectedSomethin = true;
        FlxG.sound.play(Paths.sound('confirmMenu'));

        menuItems.forEach(function(spr:FlxSprite) {
            if (curSelected != spr.ID) {
                FlxTween.tween(spr, {alpha: 0}, 0.4, {
                    ease: FlxEase.quadOut,
                    onComplete: function(twn:FlxTween) {
                        spr.kill();
                    }
                });
            } else {
                FlxFlicker.flicker(spr, 1, 0.06, false, false, function(flick:FlxFlicker) {
                    switch (daChoice) {
                        case 'story_mode':
                            MusicBeatState.switchState(new StoryMenuState());
                        case 'freeplay':
                            MusicBeatState.switchState(new FreeplayState());
                        case 'encore':
                            MusicBeatState.switchState(new EncoreState());
                        case 'sound_test':
                            MusicBeatState.switchState(new SoundTestState());
                        case 'options':
                            OptionsState.onPlayState = false;
                            MusicBeatState.switchState(new OptionsState());
                        case 'extras':
                            MusicBeatState.switchState(new ExtrasState());
                    }
                });
            }
        });
    }

    override function destroy() {
        Paths.clearUnusedMemory();
        super.destroy();
    }
}
