/// <reference types="cypress" />

/**
 * Test des exigeances 2.1 et 2.2
 *
 * Afficher l’accueil visiteur et limiter ses accès
 *
 * Pré-requis : le backend (http://localhost:8000) et le frontend
 * (http://localhost:5173) doivent tourner.
 */

describe("Afficher accueil visiteur avec accès limités", () => {
	it("Charge la page d’accueil", () => {
		cy.visit("/");
		cy.contains("Corpo Padel");
		cy.contains("Se connecter").click();
		cy.visit("/planning");
		cy.contains("Planning").should("not.exist");
	});
});
