/**
 * The design scale: every corner, colour, shadow, type size, duration, opacity and spacing in UI
 * code comes from a token. The rule is `@bokendell/tokens/rules`; this file is the repo's
 * configuration: its corner kinds, opacity steps and the paths that paint.
 */
import { createDesignScale } from "@bokendell/tokens/rules";
import { opacity, radius } from "../../tokens/tokens.shared";

export type DesignScaleRule =
	| "radius-from-token"
	| "radius-known-kind"
	| "colour-from-token"
	| "shadow-from-token"
	| "type-from-token"
	| "motion-from-token"
	| "opacity-from-token"
	| "spacing-from-token"
	| "no-outlined-button";

export const checkDesignScale = createDesignScale({
	radiusKeys: Object.keys(radius),
	opacitySteps: opacity,
	paints: /^(?:apps\/(?:mobile|web|admin)|packages\/ui\/)/,
	outOfScope: [/\/lab\//, /^packages\/scripts\//],
});
