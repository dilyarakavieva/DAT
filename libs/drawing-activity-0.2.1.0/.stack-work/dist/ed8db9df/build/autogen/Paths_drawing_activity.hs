{-# LANGUAGE CPP #-}
{-# LANGUAGE NoRebindableSyntax #-}
{-# OPTIONS_GHC -fno-warn-missing-import-lists #-}
module Paths_drawing_activity (
    version,
    getBinDir, getLibDir, getDynLibDir, getDataDir, getLibexecDir,
    getDataFileName, getSysconfDir
  ) where

import qualified Control.Exception as Exception
import Data.Version (Version(..))
import System.Environment (getEnv)
import Prelude

#if defined(VERSION_base)

#if MIN_VERSION_base(4,0,0)
catchIO :: IO a -> (Exception.IOException -> IO a) -> IO a
#else
catchIO :: IO a -> (Exception.Exception -> IO a) -> IO a
#endif

#else
catchIO :: IO a -> (Exception.IOException -> IO a) -> IO a
#endif
catchIO = Exception.catch

version :: Version
version = Version [0,2,1,0] []
bindir, libdir, dynlibdir, datadir, libexecdir, sysconfdir :: FilePath

bindir     = "C:\\Users\\kavie\\mihaskell\\app\\dat-prj\\.stack-work\\install\\5f9348ad\\bin"
libdir     = "C:\\Users\\kavie\\mihaskell\\app\\dat-prj\\.stack-work\\install\\5f9348ad\\lib\\x86_64-windows-ghc-8.10.7\\drawing-activity-0.2.1.0-AJzoBVpb0iU9c0vneXcyLG"
dynlibdir  = "C:\\Users\\kavie\\mihaskell\\app\\dat-prj\\.stack-work\\install\\5f9348ad\\lib\\x86_64-windows-ghc-8.10.7"
datadir    = "C:\\Users\\kavie\\mihaskell\\app\\dat-prj\\.stack-work\\install\\5f9348ad\\share\\x86_64-windows-ghc-8.10.7\\drawing-activity-0.2.1.0"
libexecdir = "C:\\Users\\kavie\\mihaskell\\app\\dat-prj\\.stack-work\\install\\5f9348ad\\libexec\\x86_64-windows-ghc-8.10.7\\drawing-activity-0.2.1.0"
sysconfdir = "C:\\Users\\kavie\\mihaskell\\app\\dat-prj\\.stack-work\\install\\5f9348ad\\etc"

getBinDir, getLibDir, getDynLibDir, getDataDir, getLibexecDir, getSysconfDir :: IO FilePath
getBinDir = catchIO (getEnv "drawing_activity_bindir") (\_ -> return bindir)
getLibDir = catchIO (getEnv "drawing_activity_libdir") (\_ -> return libdir)
getDynLibDir = catchIO (getEnv "drawing_activity_dynlibdir") (\_ -> return dynlibdir)
getDataDir = catchIO (getEnv "drawing_activity_datadir") (\_ -> return datadir)
getLibexecDir = catchIO (getEnv "drawing_activity_libexecdir") (\_ -> return libexecdir)
getSysconfDir = catchIO (getEnv "drawing_activity_sysconfdir") (\_ -> return sysconfdir)

getDataFileName :: FilePath -> IO FilePath
getDataFileName name = do
  dir <- getDataDir
  return (dir ++ "\\" ++ name)
