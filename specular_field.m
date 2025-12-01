function [kr_x, kr_y, kr_z, theta_i, theta_i_deg] = ...
         specular_field(nx, ny, nz, sun_dir)
% specular_field  Specular reflection direction and incidence angle.
%
% nx, ny, nz: Ny x Nx normal unit components
% sun_dir   : 1x3 unit vector (surface -> sun)

    sx = sun_dir(1); sy = sun_dir(2); sz = sun_dir(3);

    % dot(n,s)
    dot_ns = nx * sx + ny * sy + nz * sz;
    dot_ns = max(min(dot_ns, 1), -1);

    theta_i     = acos(dot_ns);
    theta_i_deg = rad2deg(theta_i);

    % incoming direction (sun -> surface)
    ki_x = -sx; ki_y = -sy; ki_z = -sz;

    % reflected: k_r = k_i + 2 (n·s) n  with k_i = -s
    kr_x = ki_x + 2 * dot_ns .* nx;
    kr_y = ki_y + 2 * dot_ns .* ny;
    kr_z = ki_z + 2 * dot_ns .* nz;

    % (optional) could normalise kr here, but numerically it's ~unit already
end