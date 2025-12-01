function dir = dir_from_az_el(az_deg, el_deg)
% dir_from_az_el  Unit vector from surface to object.
% az_deg: azimuth from +x, CCW in x-y plane
% el_deg: elevation above horizontal

    sx = cosd(el_deg) * cosd(az_deg);
    sy = cosd(el_deg) * sind(az_deg);
    sz = sind(el_deg);
    dir = [sx, sy, sz];
end
