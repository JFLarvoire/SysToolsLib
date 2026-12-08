#!/usr/bin/tclsh
######################### :encoding=UTF-8:tabSize=8: ##########################
#                                                                             #
#   Function	    b64enc                                        	      #
#                                                                             #
#   Description     Base64 encoder                                            #
#                                                                             #
#   Notes:	                                                              #
#                                                                             #
#   History:								      #
#    2017-11-17 JFL Created this program.                                     #
#    2017-11-19 JFL The base64 package is not always available.               #
#    2026-12-08 JFL Adapted to Tcl 9.					      #
#                                                                             #
#         © Copyright 2017 Hewlett Packard Enterprise Development LP          #
# Licensed under the Apache 2.0 license - www.apache.org/licenses/LICENSE-2.0 #
###############################################################################

# Global variables
set version "2026-12-08"
set script [file tail $::argv0]    ; # This script name.
set verbosity 1                    ; # 0=quiet; 1=normal; 2=verbose; 3=debug
proc Debug {} { expr $::verbosity > 2 }

#-----------------------------------------------------------------------------#
#                              Library routines                               #
#-----------------------------------------------------------------------------#

# Remove an argument from the head of a routine argument list.
proc PopArg {{name args}} {
  upvar 1 $name args
  set arg [lindex $args 0]              ; # Extract the first list element.
  set args [lrange $args 1 end]         ; # Remove the first list element.
  return $arg
}

#-----------------------------------------------------------------------------#
#                                Main routine                                 #
#-----------------------------------------------------------------------------#

set usage [subst -nobackslashes -nocommands {
Base64 encoder

Usage: $script <input >output

Options:
  -h, --help, -?        Display this help screen and exit.
  -l, --length L        Set the output line length. Default: 0=No Lines.
  -V, --version         Display this script version
}]

# Process arguments
set args $argv
set length 0

while {"$args" != ""} {
  set arg [PopArg]
  switch -- $arg {
    "-d" - "--debug" {
      incr verbosity 2
    }
    "-h" - "--help" - "-?" - "/?" {
      puts $usage
      exit 0
    }
    "-l" - "--length" {		# Set the output line length
      set length [PopArg]
    }
    "-V" - "--version" {	# Display this script version
      puts $version
      exit 0
    }
    default {
      puts stderr "Unexpected argument: $arg"
      puts stderr $usage
      exit 1
    }
  }
}

# Make sure Tcl does not change anything.
fconfigure stdin -translation binary
# Do not change the output translation, as we're just outputing ASCII.

set buf [read stdin]
set err [catch {
  package require base64	;# Not all Tcl installations have that package available
  set encoded [base64::encode -maxlen $length $buf]
  puts -nonewline $encoded
} errMsg]
if {$err} { # Revert to my old code, which is slow, but more resilient to illegal characters
  puts stderr "Error: $errMsg."
  # TODO: Provide a pure Tcl alternative
}
