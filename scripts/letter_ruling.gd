extends Control
## The ruled paper moves with the text, clipped to the same reading window.
var scroll: ScrollContainer
var body: RichTextLabel

func _draw() -> void:
    if not is_instance_valid(body):
        return
    var first := roundi(body.position.y) + 5 - scroll.scroll_vertical
    if first < 0:
        first = posmod(first, 29)
    for y in range(first, ceili(size.y), 29):
        draw_line(Vector2(0,y),Vector2(size.x-4,y),Color(.55,.55,.6,.1),1)
