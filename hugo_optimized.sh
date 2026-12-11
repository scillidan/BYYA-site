#!/bin/bash

MAXIMUM_JPG_SIZE=250
PNG_OPTIMIZATION_LEVEL=2
IMAGE_DIRS="public/docs public/posts"

if hash exiftool 2>/dev/null; then
	exiftool -all= -r $IMAGE_DIRS
else
	echo "Install perl-image-exiftool to optimize images"
fi

if hash jpegoptim 2>/dev/null; then
	find $IMAGE_DIRS -regextype posix-extended -iregex ".*\.(jpeg|jpg)" -print0 | while IFS= read -r -d '' image; do
		jpegoptim --strip-com --strip-adobe --size=$MAXIMUM_JPG_SIZE "$image"
	done
else
	echo "Install jpegoptim to optimize JPEG images"
fi

if hash optipng 2>/dev/null; then
	find $IMAGE_DIRS -regextype posix-extended -iregex ".*\.(png)" -print0 | while IFS= read -r -d '' image; do
		optipng -clobber -o $PNG_OPTIMIZATION_LEVEL "$image"
	done
else
	echo "Install optipng to optimize PNG images"
fi