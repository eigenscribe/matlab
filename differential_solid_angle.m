function solid_angle_visualizer
    % Interactive visualization of dOmega = 2pi*sin(theta)dtheta on a unit sphere

    % Parameters
    dtheta = pi/20; % small angular thickness for the band
    theta = linspace(0, pi, 200);   % polar angle
    phi = linspace(0, 2*pi, 200);   % azimuth angle
    [Theta, Phi] = meshgrid(theta, phi);

    % Create figure and axes
    fig = figure('Color', 'w', 'Name', 'Solid Angle Visualizer', 'NumberTitle', 'off');
    ax = axes('Parent', fig);
    hold(ax, 'on')
    axis(ax, 'equal', 'off')
    view(ax, 45, 25)
    title(ax, 'Differential Solid Angle Element $\Delta\Omega = 2\pi\sin{\theta}d\theta$', ...
        'FontSize', 14, 'Interpreter', 'Latex')
    colormap(ax, cool)

    % Create base sphere
    X = sin(Theta).*cos(Phi);
    Y = sin(Theta).*sin(Phi);
    Z = cos(Theta);
    surf(ax, X, Y, Z, 'FaceAlpha', 0.25, 'EdgeColor', 'none');

    % Lighting
    light(ax, 'Position', [1 1 1], 'Style', 'infinite');
    lighting(ax, 'gouraud')

    % Add the band (dOmega)
    bandSurf = surf(ax, nan(size(X)), nan(size(Y)), nan(size(Z)), ...
        'FaceColor', 'g', 'EdgeColor', 'none', 'FaceAlpha', 0.8);

    % Add polar line and theta label
    thetaLine = plot3(ax, [0 0], [0 0], [0 0], 'k-', 'LineWidth', 2);
    thetaLabel = text(ax, 0, 0, 0, '\theta', 'FontSize', 12);

    % Text annotation for dOmega
    deltaText = text(ax, 0, 0, 1.3, '', 'FontSize', 12, 'HorizontalAlignment', 'center');

    % Slider for theta
    %uicontrol('Style', 'text', 'String', '$\theta$ (radians):', 'Units', 'normalized', ...
    %    'Position', [0.15 0.02 0.2 0.04], 'BackgroundColor', 'w', 'FontSize', 10);
    
    annotation('textbox', [0.15 0.02 0.2 0.04], ...
                'String', '$\theta$ (radians):', ...
                'Interpreter', 'latex', ...
                'EdgeColor', 'none', ...
                'FontSize', 12, ...
                'BackgroundColor', 'w');
    thetaSlider = uicontrol('Style', 'slider', 'Min', 0, 'Max', pi, 'Value', pi/4, ...
        'Units', 'normalized', 'Position', [0.35 0.02 0.5 0.04], ...
        'Callback', @(src,~)updatePlot(src.Value));

    % Initiate update
    updatePlot(thetaSlider.Value);

    % ----- Nested function for updating plot -----
    function updatePlot(theta0)
        % Update band region
        bandMask = (Theta >= (theta0 - (dtheta/2))) & (Theta <= (theta0 + (dtheta/2)));
        Xb = X; Yb = Y; Zb = Z;
        Xb(~bandMask) = NaN;
        Yb(~bandMask) = NaN;
        Zb(~bandMask) = NaN;
        set(bandSurf, 'XData', Xb, 'YData', Yb, 'ZData', Zb);

        % Update polar line
        r = linspace(0, 1, 50); % radius from 0 to 1
        x_line = r .* sin(theta0) .* cos(0);
        y_line = r .* sin(theta0) .* sin(0);
        z_line = r .* cos(theta0);

        set(thetaLine, 'XData', x_line, 'YData', y_line, 'ZData', z_line);
        set(thetaLabel,'Position',[1.1*sin(theta0) 0 1.1*cos(theta0)], ...
            'String','\theta','FontSize',12);

        % Compute dOmega value
        dOmega = 2*pi*sin(theta0)*dtheta;

        % Update text
        textStr = sprintf('\\Delta \\Omega = %.3f sr \n \\theta = %.1f  deg', ...
                    dOmega, rad2deg(theta0));
        set(deltaText, 'String', textStr);
    end
    

end
