package mobile;

import haxe.io.Path;
import lime.system.System;
import sys.FileSystem;
import sys.io.File;
#if android
import androidmanager.content.Context;
#end

class StorageUtil
{
	public static final EXPORTS_FOLDER:String = "exports";

	public static var currentPath(default, null):String;

	static function findInternalPath():String{
		var path:Null<String> = null;
		#if android
		path = Context.getFilesDir();
		#end
		if(path == null || path.length == 0){
			path = System.applicationStorageDirectory;
		}
		return Path.addTrailingSlash(path);
	}

	static function createFolder(path:String):Void{
		if(path != null && path.length > 0 && !FileSystem.exists(path)){
			FileSystem.createDirectory(path);
		}
	}

	public static function init():Void{
		currentPath = findInternalPath();
		try{
			createFolder(currentPath);
			Sys.setCwd(currentPath);
		}
		catch(e){}
	}

	public static function getExportsPath():String{
		createFolder(EXPORTS_FOLDER);
		return EXPORTS_FOLDER;
	}

	public static function exportFile(name:String, content:String):String{
		var path:String = Path.join([getExportsPath(), Path.withoutDirectory(name)]);
		File.saveContent(path, content);
		return path;
	}
}
