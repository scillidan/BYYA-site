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
	have_jpegoptim=1
else
	have_jpegoptim=0
	echo "Install jpegoptim to optimize JPEG images"
fi

if hash optipng 2>/dev/null; then
	have_optipng=1
else
	have_optipng=0
	echo "Install optipng to optimize PNG images"
fi

# Some camera files have a .png extension but JPEG data, so detect by content.
find $IMAGE_DIRS -type f -regextype posix-extended -iregex ".*\.(jpeg|jpg|png)" -print0 | while IFS= read -r -d '' image; do
	case "$(od -An -tx1 -N4 "$image" | tr -d ' \n')" in
		89504e47*)
			if [ $have_optipng -eq 1 ]; then
				optipng -clobber -o $PNG_OPTIMIZATION_LEVEL "$image" || echo "optipng failed: $image"
			fi
			;;
		ffd8ff*)
			if [ $have_jpegoptim -eq 1 ]; then
				jpegoptim --strip-com --strip-adobe --size=$MAXIMUM_JPG_SIZE "$image" || echo "jpegoptim failed: $image"
			fi
			;;
		*)
			echo "Skip (not PNG/JPEG): $image"
			;;
	esac
done
