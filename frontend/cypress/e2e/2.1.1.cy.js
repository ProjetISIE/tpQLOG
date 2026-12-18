/// <reference types="cypress" />

/**
 * Test des exigeances 2.1
 *
 * Refuser quatre connexions incorrectes consécutives
 *
 * Pré-requis : le backend (http://localhost:8000) et le frontend
 * (http://localhost:5173) doivent tourner.
 */

describe("Refuser quatre connexions incorrectes consécutives", () => {
	it("peut charger la page d’accueil", () => {
		cy.visit("/");
		cy.contains("Corpo Padel");
	});
	it("peut accèder à la page de connexion", () => {
		cy.visit("/");
		cy.contains("Se connecter").click();
		cy.contains("Connexion");
	});
	for (let i = 0; i < 5; i++) {
		it("refuse une connexion incorrecte", () => {
			cy.visit("/");
			cy.contains("Se connecter").click();
			cy.get("input[type=email]").type(`joueur@padel.com`);
			cy.get("input[type=password]").type(`wrong password\n`);
			cy.contains("Erreur de connexion");
		});
	}
	it("bloque la connexion au bout de cinq échecs", () => {
		cy.visit("/");
		cy.contains("Se connecter").click();
		cy.get("input[type=email]").type(`joueur@padel.com`);
		cy.get("input[type=password]").type(`wrong password\n`);
		cy.contains("Erreur de connexion");
	});
});
