/** A placeholder Worker until the app has one: point `main` in app.run.ts at the app's entry instead. */
export default {
	fetch: () => new Response("<app>"),
} satisfies ExportedHandler;
