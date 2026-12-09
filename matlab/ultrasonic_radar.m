% Desktop 2D Ultrasonic Radar - Live Polar Plot
clear; clc; close all;

% --- Configuration ---
port = "COM6";      
baudRate = 9600;
maxRange = 60;      % Max radar display radius in cm

% --- Open Serial Connection ---
s = serialport(port, baudRate);
configureTerminator(s, "LF");
flush(s);
pause(2);           % Wait for Arduino UNO to finish auto-reset

% --- Build Polar Radar Display ---
fig = figure('Name', '2D Ultrasonic Radar', 'Color', 'k');
ax = polaraxes(fig);
ax.ThetaLim = [0 180];          % Half-circle sweep (0 to 180 deg)
ax.RLim = [0 maxRange];         % Distance ring limit
ax.Color = 'k';                 % Black radar background
ax.ThetaColor = 'g';            % Green angle labels
ax.RColor = 'g';                % Green range labels
ax.GridColor = [0 0.6 0];
ax.GridAlpha = 0.6;
hold(ax, 'on');

% Pre-allocate handles for fast live updates
anglesDeg = 0:2:180;
distances = nan(size(anglesDeg));
sweepLine = polarplot(ax, [0 0], [0 maxRange], 'g-', 'LineWidth', 1.5);
targetDots = polarplot(ax, deg2rad(anglesDeg), distances, 'ro', ...
    'MarkerFaceColor', 'r', 'MarkerSize', 6);

% --- Live Read & Plot Loop
while ishandle(fig)
    if s.NumBytesAvailable > 0
        rawLine = readline(s);
        parts = split(strtrim(rawLine), ",");

        if numel(parts) == 2
            angle = str2double(parts(1));
            dist  = str2double(parts(2));

            if ~isnan(angle) && ~isnan(dist) && angle >= 0 && angle <= 180
                % Update the sweeping green radar beam
                thetaRad = deg2rad(angle);
                set(sweepLine, 'ThetaData', [thetaRad thetaRad], ...
                    'RData', [0 maxRange]);

                % Store valid hits within maxRange, clear out-of-range spots
                idx = round(angle / 2) + 1;
                if dist > 0 && dist <= maxRange
                    distances(idx) = dist;
                else
                    distances(idx) = NaN;
                end

                set(targetDots, 'RData', distances);
                drawnow limitrate;
            end
        end
    end
end

% --- Clean Up Serial Port on Close ---
clear s;
disp("Radar stopped and COM port released.");