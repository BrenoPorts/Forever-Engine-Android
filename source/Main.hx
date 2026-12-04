package;

import androidmanager.callback.Callback;
import androidmanager.view.Window;
import flixel.FlxG;
import flixel.FlxGame;
import flixel.FlxState;
import flixel.util.FlxColor;
import haxe.CallStack;
import lime.app.Application;
import meta.*;
import meta.data.PlayerSettings;
import meta.state.PlayState;
import mobile.MobileInput;
import mobile.StorageUtil;
import openfl.Assets;
import openfl.Lib;
import openfl.display.Sprite;
import openfl.events.Event;
import openfl.events.UncaughtErrorEvent;
import sys.io.File;

using StringTools;

class Main extends Sprite
{
	public static var gameWidth:Int = 1280;
	public static var gameHeight:Int = 720;

	public static var mainClassState:Class<FlxState> = Init;
	public static var framerate:Int = 120;

	public static var gameVersion:String = '0.2.4.2';

	var skipSplash:Bool = true;
	var infoCounter:InfoHud;

	public static var gameWeeks:Array<Dynamic> = [
		[['Tutorial'], ['gf'], [FlxColor.fromRGB(129, 100, 223)], 'Funky Beginnings'],
		[
			['Bopeebo', 'Fresh', 'Dadbattle'],
			['dad', 'dad', 'dad'],
			[FlxColor.fromRGB(129, 100, 223)],
			'vs. DADDY DEAREST'
		],
		[
			['Spookeez', 'South', 'Monster'],
			['spooky', 'spooky', 'monster'],
			[FlxColor.fromRGB(30, 45, 60)],
			'Spooky Month'
		],
		[
			['Pico', 'Philly-Nice', 'Blammed'],
			['pico'],
			[FlxColor.fromRGB(111, 19, 60)],
			'vs. Pico'
		],
		[
			['Satin-Panties', 'High', 'Milf'],
			['mom'],
			[FlxColor.fromRGB(203, 113, 170)],
			'MOMMY MUST MURDER'
		],
		[
			['Cocoa', 'Eggnog', 'Winter-Horrorland'],
			['parents-christmas', 'parents-christmas', 'monster-christmas'],
			[FlxColor.fromRGB(141, 165, 206)],
			'RED SNOW'
		],
		[
			['Senpai', 'Roses', 'Thorns'],
			['senpai', 'senpai', 'spirit'],
			[FlxColor.fromRGB(206, 106, 169)],
			"hating simulator ft. moawling"
		],
	];

	public static function main():Void
	{
		Lib.current.addChild(new Main());
	}

	public function new()
	{
		super();

		Lib.current.loaderInfo.uncaughtErrorEvents.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, onCrash);

		addChild(new FlxGame(gameWidth, gameHeight, mainClassState, framerate, framerate, skipSplash, true));

		PlayerSettings.init();

		infoCounter = new InfoHud(10, 3, 0xFFFFFF, true);
		addChild(infoCounter);

		Lib.current.stage.addEventListener(Event.RESIZE, onResize);
		onResize();

		Window.keepScreenOn = true;
		Window.immersive = true;
		Callback.init();
		Callback.onPause.add(onAppPause);

		FlxG.mouse.visible = false;
		FlxG.android.preventDefaultKeys = [BACK];
		MobileInput.init();
	}

	function onResize(?event:Event):Void
	{
		if (infoCounter == null)
			return;

		var stage = Lib.current.stage;
		var scale:Float = Math.min(stage.stageWidth / gameWidth, stage.stageHeight / gameHeight);
		var offsetX:Float = (stage.stageWidth - gameWidth * scale) / 2;
		var offsetY:Float = (stage.stageHeight - gameHeight * scale) / 2;

		infoCounter.scaleX = infoCounter.scaleY = scale * 1.5;
		infoCounter.x = offsetX + 10 * scale;
		infoCounter.y = offsetY + 3 * scale;
	}

	function onAppPause():Void
	{
		if (Std.isOfType(FlxG.state, PlayState) && FlxG.state.subState == null)
			MobileInput.inject(PAUSE);
	}

	public static function framerateAdjust(input:Float)
	{
		return input * (60 / FlxG.drawFramerate);
	}

	public static var lastState:FlxState;

	public static function switchState(curState:FlxState, target:FlxState)
	{
		lastState = curState;
		mainClassState = Type.getClass(target);
		FlxG.switchState(() -> target);
	}

	public static function updateFramerate(newFramerate:Int)
	{
		if (newFramerate > FlxG.updateFramerate)
		{
			FlxG.updateFramerate = newFramerate;
			FlxG.drawFramerate = newFramerate;
		}
		else
		{
			FlxG.drawFramerate = newFramerate;
			FlxG.updateFramerate = newFramerate;
		}
	}

	public static function dumpCache()
	{
		@:privateAccess
		for (key in FlxG.bitmap._cache.keys())
		{
			var obj = FlxG.bitmap._cache.get(key);
			if (obj != null && !obj.persist)
			{
				Assets.cache.removeBitmapData(key);
				FlxG.bitmap._cache.remove(key);
				obj.destroy();
			}
		}
		Assets.cache.clear("songs");
	}

	function onCrash(e:UncaughtErrorEvent):Void
	{
		var errMsg:String = '';
		for (stackItem in CallStack.exceptionStack(true))
		{
			switch (stackItem)
			{
				case FilePos(s, file, line, column):
					errMsg += file + ' (line ' + line + ')\n';
				default:
			}
		}

		errMsg += '\nUncaught Error: ' + e.error;

		try
		{
			var dateNow:String = Date.now().toString().replace(' ', '_').replace(':', '-');
			File.saveContent(StorageUtil.getCrashPath() + 'FE_' + dateNow + '.txt', errMsg + '\n');
		}
		catch (error:Dynamic) {}

		Application.current.window.alert(errMsg, 'Forever Engine crashed');
		Sys.exit(1);
	}
}
