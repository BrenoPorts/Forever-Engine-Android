package meta;

import flixel.FlxBasic;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSubState;
import flixel.addons.transition.FlxTransitionableState;
import flixel.math.FlxRect;
import flixel.util.FlxTimer;
import meta.*;
import meta.data.*;
import meta.data.Conductor.BPMChangeEvent;
import meta.data.dependency.FNFUIState;
import meta.Controls.Control;
import mobile.Hitbox;
import mobile.MobileButton;
import mobile.MobileControls;
import mobile.MobileInput;

/* 
	Music beat state happens to be the first thing on my list of things to add, it just so happens to be the backbone of
	most of the project in its entirety. It handles a couple of functions that have to do with actual music and songs and such.

	I'm not going to change any of this because I don't truly understand how songplaying works, 
	I mostly just wanted to rewrite the actual gameplay side of things.
 */
class MusicBeatState extends FNFUIState
{
	// original variables extended from original game source
	private var lastBeat:Float = 0;
	private var lastStep:Float = 0;

	public var curStep:Int = 0;
	public var curBeat:Int = 0;

	private var controls(get, never):Controls;

	inline function get_controls():Controls
		return PlayerSettings.player1.controls;

	public var hitbox:Hitbox;
	public var backButton:MobileButton;
	public var pauseButton:MobileButton;

	var mobileCamera:FlxCamera;

	function getMobileCamera():FlxCamera
	{
		if (mobileCamera == null)
			mobileCamera = MobileControls.createCamera();
		return mobileCamera;
	}

	public function enableTouchMenu():Void
	{
		MobileInput.addSwipeState(this);
	}

	public function addBackButton():Void
	{
		backButton = MobileControls.createBackButton(this, getMobileCamera());
		add(backButton);
	}

	public function addPauseButton(invisible:Bool = false):Void
	{
		pauseButton = MobileControls.createPauseButton(this, getMobileCamera());
		if (invisible)
			pauseButton.alpha = 0.00001;
		add(pauseButton);
	}

	public function addHitbox(invisible:Bool = false):Void
	{
		hitbox = MobileControls.createHitbox(this, getMobileCamera(), invisible);
		add(hitbox);
	}

	function touchList(items:Array<Dynamic>, selected:Int, change:Int->Void):Void
	{
		MobileControls.handleList(this, cast items, selected, change);
	}

	function touchTap(?object:FlxBasic, control:Control):Bool
	{
		return MobileControls.handleTap(this, object, control);
	}

	override function destroy()
	{
		MobileInput.removeSwipeState(this);
		MobileControls.destroyCamera(mobileCamera);
		mobileCamera = null;
		super.destroy();
	}

	// class create event
	override function create()
	{
		// dump the cache if you're going elsewhere
		if (Main.lastState != this)
			Main.dumpCache();

		super.create();

	}

	// class 'step' event
	override function update(elapsed:Float)
	{
		updateContents();

		super.update(elapsed);
	}

	public function updateContents()
	{
		// everyStep();
		var oldStep:Int = curStep;

		updateCurStep();
		updateBeat();

		if (oldStep != curStep && curStep > 0)
			stepHit();
	}

	public function updateBeat():Void
	{
		curBeat = Math.floor(curStep / 4);
	}

	public function updateCurStep():Void
	{
		var lastChange:BPMChangeEvent = {
			stepTime: 0,
			songTime: 0,
			bpm: 0
		}
		for (i in 0...Conductor.bpmChangeMap.length)
		{
			if (Conductor.songPosition >= Conductor.bpmChangeMap[i].songTime)
				lastChange = Conductor.bpmChangeMap[i];
		}

		curStep = lastChange.stepTime + Math.floor((Conductor.songPosition - lastChange.songTime) / Conductor.stepCrochet);
	}

	public function stepHit():Void
	{
		if (curStep % 4 == 0)
			beatHit();
	}

	public function beatHit():Void
	{
		// used for updates when beats are hit in classes that extend this one
	}
}

class MusicBeatSubState extends FlxSubState
{
	public function new()
	{
		super();
	}

	private var lastBeat:Float = 0;
	private var lastStep:Float = 0;

	private var curStep:Int = 0;
	private var curBeat:Int = 0;
	private var controls(get, never):Controls;

	inline function get_controls():Controls
		return PlayerSettings.player1.controls;

	public var hitbox:Hitbox;
	public var backButton:MobileButton;
	public var pauseButton:MobileButton;

	var mobileCamera:FlxCamera;

	function getMobileCamera():FlxCamera
	{
		if (mobileCamera == null)
			mobileCamera = MobileControls.createCamera();
		return mobileCamera;
	}

	public function enableTouchMenu():Void
	{
		MobileInput.addSwipeState(this);
	}

	public function addBackButton():Void
	{
		backButton = MobileControls.createBackButton(this, getMobileCamera());
		add(backButton);
	}

	public function addPauseButton(invisible:Bool = false):Void
	{
		pauseButton = MobileControls.createPauseButton(this, getMobileCamera());
		if (invisible)
			pauseButton.alpha = 0.00001;
		add(pauseButton);
	}

	public function addHitbox(invisible:Bool = false):Void
	{
		hitbox = MobileControls.createHitbox(this, getMobileCamera(), invisible);
		add(hitbox);
	}

	function touchList(items:Array<Dynamic>, selected:Int, change:Int->Void):Void
	{
		MobileControls.handleList(this, cast items, selected, change);
	}

	function touchTap(?object:FlxBasic, control:Control):Bool
	{
		return MobileControls.handleTap(this, object, control);
	}

	override function destroy()
	{
		MobileInput.removeSwipeState(this);
		MobileControls.destroyCamera(mobileCamera);
		mobileCamera = null;
		super.destroy();
	}

	override function update(elapsed:Float)
	{
		// everyStep();
		var oldStep:Int = curStep;

		updateCurStep();
		curBeat = Math.floor(curStep / 4);

		if (oldStep != curStep && curStep > 0)
			stepHit();

		super.update(elapsed);
	}

	private function updateCurStep():Void
	{
		var lastChange:BPMChangeEvent = {
			stepTime: 0,
			songTime: 0,
			bpm: 0
		}
		for (i in 0...Conductor.bpmChangeMap.length)
		{
			if (Conductor.songPosition > Conductor.bpmChangeMap[i].songTime)
				lastChange = Conductor.bpmChangeMap[i];
		}

		curStep = lastChange.stepTime + Math.floor((Conductor.songPosition - lastChange.songTime) / Conductor.stepCrochet);
	}

	public function stepHit():Void
	{
		if (curStep % 4 == 0)
			beatHit();
	}

	public function beatHit():Void
	{
		// do literally nothing dumbass
	}
}
