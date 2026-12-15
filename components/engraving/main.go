// Compile a portrait illustration into six impressions and one passport stamp.
// The six separate impressions share exact registration, edge strokes and grain.
package main

import (
	"crypto/sha256"
	"fmt"
	"image"
	"image/color"
	"image/draw"
	"image/jpeg"
	"image/png"
	"math"
	"os"
	"path/filepath"
	"strconv"
)

const w = 864
const h = 1152

func unit(v float64) float64 { return min(1., max(0., v)) }
func blend(a, b color.RGBA, t float64) color.RGBA {
	m := int(unit(t) * 256)
	s := 256 - m
	return color.RGBA{uint8((int(a.R)*s + int(b.R)*m) >> 8), uint8((int(a.G)*s + int(b.G)*m) >> 8), uint8((int(a.B)*s + int(b.B)*m) >> 8), 255}
}
func save(name string, img image.Image, quality int) error {
	file, err := os.CreateTemp(filepath.Dir(name), ".impression-*.jpg")
	if err != nil {
		return err
	}
	defer os.Remove(file.Name())
	encodeErr := jpeg.Encode(file, img, &jpeg.Options{Quality: quality})
	closeErr := file.Close()
	if encodeErr != nil {
		return encodeErr
	}
	if closeErr != nil {
		return closeErr
	}
	if err := os.Chmod(file.Name(), 0644); err != nil {
		return err
	}
	return os.Rename(file.Name(), name)
}
func compile(path, output string) error {
	key := filepath.Base(path)
	f, err := os.Open(path)
	if err != nil {
		return err
	}
	defer f.Close()
	im, err := png.Decode(f)
	if err != nil {
		return fmt.Errorf("read PNG: %w", err)
	}
	if im.Bounds() != image.Rect(0, 0, w, h) {
		return fmt.Errorf("PNG must be %d × %d, got %d × %d", w, h, im.Bounds().Dx(), im.Bounds().Dy())
	}
	src := image.NewRGBA(im.Bounds())
	draw.Draw(src, src.Bounds(), im, image.Point{}, draw.Src)
	// An engraving is built from the light paper, the incised key lines, the
	// principal motif, the setting, the foreground and a final red ink pass.
	plates := [6]*image.RGBA{}
	for i := range plates {
		plates[i] = image.NewRGBA(src.Bounds())
	}
	lum := make([]int, w*h)
	for y := 0; y < h; y++ {
		for x := 0; x < w; x++ {
			c := src.RGBAAt(x, y)
			lum[y*w+x] = (int(c.R)*64 + int(c.G)*168 + int(c.B)*24) >> 8
		}
	}
	get := func(x, y int) int { return lum[min(h-1, max(0, y))*w+min(w-1, max(0, x))] }
	seed := sha256.Sum256([]byte(key))
	p := [3]float64{.44 + .12*float64(seed[0])/255, .435 + .115*float64(seed[1])/255, .465}
	red := color.RGBA{186, 64, 28, 255}
	ink := color.RGBA{9, 44, 46, 255}
	paper := color.RGBA{249, 242, 220, 255}
	mid := color.RGBA{178, 199, 177, 255}
	phi := float64(seed[2]) / 23.
	// Terrain and pen strokes are locked to pixel coordinates throughout the series.
	var dx, dx2 [w]float64
	for x := 0; x < w; x++ {
		dx[x] = math.Sin(float64(x)*.019 + phi)
		dx2[x] = math.Cos(float64(x)*.057 + phi)
	}
	for y := 0; y < h; y++ {
		v := float64(y) / h
		wave := math.Sin(v*31 + phi)
		short := math.Cos(v*90 + phi)
		for x := 0; x < w; x++ {
			u := float64(x) / w
			c := src.RGBAAt(x, y)
			l := float64(lum[y*w+x])
			a := unit((238 - l) / 214)
			// Leave small delicate cuts readable on the colour e-ink panel.
			t := unit(a * (.85 + .15*a))
			tint := unit((float64(c.R)-float64(c.G)-27)/60) * unit((250-l)/55)
			full := blend(paper, mid, unit(t*2.55))
			full = blend(full, ink, unit((t-.39)/.61))
			full = blend(full, c, .38)
			full = blend(full, blend(red, c, .44), tint)
			edge := max(get(x-3, y), get(x+3, y), get(x, y+3), get(x, y-3), get(x-2, y-2), get(x+2, y+2)) - int(l)
			fine := unit((float64(edge) - 55.) / 141.)
			// A light drypoint precedes the first inking.
			grain := float64((x*373+y*119+(x*y)%37)%31) / 31.
			sketch := blend(paper, ink, (.09*t+.49*fine)*(.78+.22*grain))
			a1 := (u - p[0]) / .46
			a2 := (v - p[1]) / .31
			r := math.Sqrt(a1*a1 + a2*a2)
			d := r + .045*dx[x] + .031*wave + .012*(short+dx2[x]) + .04*grain
			mono := blend(paper, ink, t)
			// A key area, the surroundings, then near and distant planes receive ink.
			z := v + .044*dx[x] + .022*wave + .01*(short+dx2[x]) + .018*grain
			f0 := unit((.23-z)*9) * .62
			f1 := max(f0, unit((.76-d)*5.2))
			f2 := max(f1, unit((1.12-d)*4.3), unit((.402-z)*8)*.84)
			f3 := max(f2, unit((1.39-d)*4), unit((.762-z)*6))
			f4 := max(f3, unit((1.045-z)*4), .59)
			for j, coverage := range [5]float64{f0, f1, f2, f3, f4} {
				// The red key block is reserved for the final impression.
				base := blend(sketch, mono, coverage*(.7+float64(j)*.061))
				if j == 4 {
					base = blend(base, full, .25*(1-tint))
				}
				plates[j].SetRGBA(x, y, base)
			}
			plates[5].SetRGBA(x, y, full)
		}
	}
	if err := os.MkdirAll(output, 0755); err != nil {
		return err
	}
	for i, q := range []int{82, 84, 84, 84, 85, 90} {
		if err := save(filepath.Join(output, "stage-"+strconv.Itoa(i+1)+".jpg"), plates[i], q); err != nil {
			return err
		}
	}
	// The passport loads a small crop of the finished impression.
	top := min(h-448, max(0, int(p[2]*h)-224))
	return save(filepath.Join(output, "stamp.jpg"), plates[5].SubImage(image.Rect(48, top, 816, top+448)), 90)
}
func main() {
	if len(os.Args) != 3 {
		fmt.Fprintln(os.Stderr, "usage: go run main.go INPUT.png OUTPUT_DIR")
		os.Exit(2)
	}
	if err := compile(os.Args[1], os.Args[2]); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}
