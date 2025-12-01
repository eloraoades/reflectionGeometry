function glint_weight = glint_weight_from_specular( ...
                          kr_x, kr_y, kr_z, sensor_dir, sigma0_deg)
% glint_weight_from_specular
%   Compute glint weight = Gaussian in angle between specular dir and sensor.

    sigma0_rad = deg2rad(sigma0_deg);

    vx = sensor_dir(1);
    vy = sensor_dir(2);
    vz = sensor_dir(3);

    dot_vk = kr_x * vx + kr_y * vy + kr_z * vz;
    dot_vk = max(min(dot_vk, 1), -1);

    theta_glint = acos(dot_vk);
    glint_weight = exp(-(theta_glint.^2) ./ (2 * sigma0_rad^2));
end
