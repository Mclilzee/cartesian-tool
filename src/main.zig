const std = @import("std");
const ArrayList = std.ArrayList;
const rl = @import("raylib");
const print = std.debug.print;

const screen_width = 1200;
const screen_half_width = screen_width / 2;
const screen_height = 1200;
const screen_half_height = screen_height / 2;
const tiles = 10;
const half_tiles = tiles / 2;
const font_size = 20;
const font_size_padding = font_size / 4;
const width = screen_width / tiles;
const height = screen_height / tiles;
const half_width = width / 2;
const half_height = height / 2;

const Circle = struct {
    x: f32,
    y: f32,
    r: f32,
    color: rl.Color = rl.Color.red,

    const Self = @This();

    fn draw(self: Self) void {
        const x: i32 = @trunc(@mulAdd(f64, self.x, @floatFromInt(width), screen_half_width));
        const y: i32 = @trunc(screen_half_height - self.y * @as(comptime_float, @floatFromInt(height)));
        rl.drawCircle(x, y, self.r, self.color);
    }
};

const Vec = struct {
    x: f64,
    y: f64,
    color: rl.Color = rl.Color.black,
    points_to: ?*Vec = null,

    const Self = @This();

    fn draw(self: Self) void {
        const x: i32 = @trunc(@mulAdd(f64, self.x, @floatFromInt(width), screen_half_width));
        const y: i32 = @trunc(screen_half_height - self.y * @as(comptime_float, @floatFromInt(height)));
        rl.drawCircle(x, y, 4, self.color);
        var buf: [64]u8 = undefined;
        const str = std.fmt.bufPrintSentinel(&buf, "({d:.2},{d:.2})", .{ self.x, self.y }, 0) catch "unknown";
        rl.drawText(str, x + 10, y, font_size, self.color);
        if (self.points_to) |dist| {
            const dist_x: i32 = @trunc(@mulAdd(f64, dist.x, @floatFromInt(width), screen_half_width));
            const dist_y: i32 = @trunc(screen_half_height - dist.y * @as(comptime_float, @floatFromInt(height)));
            rl.drawLine(x, y, dist_x, dist_y, self.color);
        }
    }
};

pub fn main(init: std.process.Init) anyerror!void {
    const arena = init.arena.allocator();

    rl.initWindow(screen_width, screen_height, "raylib-zig [core] example - basic window");
    defer rl.closeWindow();
    rl.setTargetFPS(60);
    var vectors = try ArrayList(Vec).initCapacity(arena, 8);
    var circles = try ArrayList(Circle).initCapacity(arena, 8);
    try vectors.append(arena, .{ .x = 1, .y = 1, .color = rl.Color.red });
    try vectors.append(arena, .{ .x = 2, .y = 2, .color = rl.Color.green });
    try vectors.append(arena, .{ .x = 1.5, .y = 4.0 / 3.0, .color = rl.Color.blue });

    var circle: ?Circle = null;
    while (!rl.windowShouldClose()) {
        rl.beginDrawing();
        defer rl.endDrawing();
        defer drawGrid();
        rl.clearBackground(.white);

        const mouse_pos = getNormalizedMousePos();
        if (rl.isMouseButtonPressed(.left)) {
            try vectors.append(arena, .{ .x = mouse_pos.x, .y = mouse_pos.y });
        }

        if (rl.isMouseButtonDown(.right)) {
            if (circle == null) {
                circle = Circle{ .x = mouse_pos.x, .y = mouse_pos.y, .r = 0 };
            }

            circle.?.r = (mouse_pos.x - circle.?.x) * 20;
            circle.?.draw();
        } else if (rl.isMouseButtonReleased(.right)) {
            try circles.append(arena, circle.?);
            circle = null;
        }
        drawElements(circles.items);
        drawElements(vectors.items);
    }
}

fn drawElements(elements: anytype) void {
    for (elements) |element| {
        element.draw();
    }
}

fn getNormalizedMousePos() rl.Vector2 {
    const pos = rl.getMousePosition();
    const x = (pos.x - screen_half_width) / screen_width * tiles;
    const y = (pos.y - screen_half_height) / screen_height * -tiles;
    var buf: [64]u8 = undefined;
    const str = std.fmt.bufPrintSentinel(&buf, "({d:.2},{d:.2})", .{ x, y }, 0) catch "unknown";
    rl.drawText(str, @trunc(pos.x + 10), @trunc(pos.y + 10), font_size, rl.Color.light_gray);
    return rl.Vector2.init(x, y);
}

fn drawGrid() void {
    rl.drawRectangle(0, screen_half_height - 1, screen_width, 2, rl.Color.black);
    rl.drawRectangle(screen_half_width - 1, 0, 2, screen_height, rl.Color.black);
    for (1..half_tiles) |tile| {
        const x = @as(i32, @intCast(tile)) * width;
        const y = @as(i32, @intCast(tile)) * height;

        var buf: [64]u8 = undefined;

        rl.drawCircle(screen_half_width + x, screen_half_height, 4, rl.Color.red);
        rl.drawCircle(screen_half_width - x, screen_half_height, 4, rl.Color.red);
        var str = std.fmt.bufPrintSentinel(&buf, "{d}", .{tile}, 0) catch "x";
        // X
        rl.drawText(str, screen_half_width + x + 2, screen_half_height + 10, font_size, rl.Color.black);
        // Y
        rl.drawText(str, screen_half_width + 20, screen_half_height - y, font_size, rl.Color.black);
        rl.drawCircle(screen_half_width, screen_half_height + y, 4, rl.Color.red);
        rl.drawCircle(screen_half_width, screen_half_height - y, 4, rl.Color.red);

        str = std.fmt.bufPrintSentinel(&buf, "-{d}", .{tile}, 0) catch "x";
        // -X
        rl.drawText(str, screen_half_width - x + 2, screen_half_height + 10, font_size, rl.Color.black);
        // -Y
        rl.drawText(str, screen_half_width + 15, screen_half_height + y, font_size, rl.Color.black);
    }
}
