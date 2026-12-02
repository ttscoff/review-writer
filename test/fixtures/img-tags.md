Quoted title only: {% img aligncenter /uploads/2023/04/md_to_bike-800.jpg 800 304 "Bike title" %}

Title and alt: {% img aligncenter zoom /uploads/2024/04/affinity-template-800.jpg 800 571 "Affinity title" "Affinity alt" %}

No title or size: {% img alignright /uploads/2014/11/te-touch.jpg %}

Width and height only: {% img alignright /uploads/2014/11/sized.jpg 350 234 %}

No class: {% img /uploads/2012/10/no-class.jpg "No class title" %}

Remote URL with bare title: {% img aligncenter http://example.com/Instatim.png 600 300 Instatim %}

Tag split across lines:
{% img aligncenter shadow /uploads/2025/04/leader-bunch-config.jpg 765 418
"Leader Key config" %}

Brackets in alt: {% img aligncenter /uploads/2026/01/brackets.jpg 100 100 "A [note] title" %}

Parentheses in path: {% img /uploads/2026/01/shot(1).png %}

Inline code is left alone: `{% img /uploads/code-span.jpg %}`

```
{% img /uploads/code-fence.jpg %}
```

Ribbons still work: {% topapp 3 %}

Tag with no path stays put: {% img nopath.png %}
