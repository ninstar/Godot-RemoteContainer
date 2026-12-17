# RemoteContainer

RemoteContainer pushes its own transform and/or offset transform to another Control derived node in the scene.

<img src="./examples/remote_container/screenshot.svg" alt="Example" width="100%">

## Description

**RemoteContainer** combines the functionality of [**RemoteTransform2D**][remotetransform2d] and [**Container**][container], it remotely updates another **Control** node's size, position (in global or local coordinates), rotation, scale, pivot offset, minimum and/or maximum size.

It can use values from the base transform of the RemoteContainer, the offset transform, or both. The input and output order of the values can be changed as well: transform to offset, offset to transform, etc...

## Documentation

Once the add-on is enabled in your project, all relevant information on how to use it can be accessed via <img src="https://github.com/godotengine/godot/raw/master/editor/icons/HelpSearch.svg" width="16px"> **Search Help**.

## Download

Get it from the [latest release][latest] page or from the [Godot Asset Store][page].

[![Asset Store Page](https://github.com/ninstar/gdProject/raw/refs/heads/main/.github/store.svg)][page]

> [!TIP]
> This add-on is also provided as part of a larger collection of Godot add-ons: [github.com/ninstar/**gdProject**](https://github.com/ninstar/gdProject)

[latest]: https://github.com/ninstar/Godot-RemoteContainer/releases/latest
[page]: https://store.godotengine.org/asset/ninstar/remote-container
[remotetransform2d]: https://docs.godotengine.org/en/stable/classes/class_remotetransform2d.html
[container]: https://docs.godotengine.org/en/stable/classes/class_container.html
