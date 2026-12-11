.pragma library


function clamp(value, minimum, maximum) {
    return Math.max(minimum, Math.min(maximum, value));
}


function springStep(position, velocity, target, omega, dt) {
    const w = Math.max(0.001, omega);
    const time = clamp(dt, 0, 0.1);
    if (!(time > 0))
        return { position: position, velocity: velocity };
    const decay = Math.exp(-w * time);
    const a = position - target;
    const b = velocity + w * a;
    const na = (a + b * time) * decay;
    return { position: target + na, velocity: b * decay - w * na };
}

function trackingOmega(lagMs) {
    return 2000 / Math.max(1, lagMs);
}

function settleOmega(settleMs) {
    return 5850 / Math.max(1, settleMs);
}


function factorForDistance(distance, radius, curve) {
    const reach = Math.max(1, radius);
    if (!(distance < reach))
        return 0;
    const t = clamp(distance / reach, 0, 1);
    if (curve === "gaussian") {
        const sigma = reach / 2.5;
        const cutoff = Math.exp(-(reach * reach) / (2 * sigma * sigma));
        return Math.max(0, (Math.exp(-(distance * distance) / (2 * sigma * sigma)) - cutoff) / (1 - cutoff));
    }
    return 0.5 * (1 + Math.cos(Math.PI * t));
}

function weightForDistance(distance, radius, curve, strength) {
    return factorForDistance(distance, radius, curve) * clamp(strength, 0, 1);
}


function _cosineIntegral(x, r) {
    const t = clamp(x, -r, r);
    return 0.5 * (t + (r / Math.PI) * Math.sin(Math.PI * t / r));
}

function cellAverage(center, halfWidth, pointer, radius, curve) {
    const reach = Math.max(1, radius);
    const h = Math.max(0.5, halfWidth);
    const a = center - h - pointer;
    const b = center + h - pointer;
    if (a >= reach || b <= -reach)
        return 0;
    if (curve !== "gaussian")
        return (_cosineIntegral(b, reach) - _cosineIntegral(a, reach)) / (b - a);
    const n = 12;
    const step = (b - a) / n;
    let sum = 0;
    for (let i = 0; i <= n; i++) {
        const x = a + i * step;
        const w = (i === 0 || i === n) ? 1 : (i % 2 === 1 ? 4 : 2);
        sum += w * factorForDistance(Math.abs(x), reach, curve);
    }
    return (sum * step / 3) / (b - a);
}

function cellWeight(center, halfWidth, pointer, radius, curve, strength, peak) {
    const average = cellAverage(center, halfWidth, pointer, radius, curve);
    return clamp(average / Math.max(0.0001, peak), 0, 1) * clamp(strength, 0, 1);
}


function contentScale(weight, scaleMax, contentFactor) {
    return 1 + Math.max(0, scaleMax - 1) * clamp(weight, 0, 1) * Math.max(0, contentFactor);
}

function layoutExtra(weight, scaleMax, extent, contentFactor, dynamicSpacing) {
    if (!dynamicSpacing)
        return 0;
    return Math.max(0, extent) * (contentScale(weight, scaleMax, contentFactor) - 1);
}


function slotCell(lensCell, magExtent, magFactor, fromBody, iconExtent, iconPitch) {
    if (!fromBody)
        return Math.max(1, lensCell);
    return Math.max(1, Math.max(1, iconPitch) * Math.max(0, magExtent) * Math.max(0, magFactor) / Math.max(1, iconExtent));
}

function toSlotSpace(p, cells) {
    const n = cells ? cells.length : 0;
    if (n === 0)
        return p;
    const first = cells[0];
    if (p <= first.lensStart)
        return first.slotStart - (first.lensStart - p);
    for (let i = 0; i < n; i++) {
        const c = cells[i];
        const end = c.lensStart + c.lensCell;
        if (p <= end || i === n - 1) {
            if (p > end)
                return c.slotStart + c.slotCell + (p - end);
            const f = clamp((p - c.lensStart) / Math.max(1, c.lensCell), 0, 1);
            return c.slotStart + f * c.slotCell;
        }
    }
    return p;
}

