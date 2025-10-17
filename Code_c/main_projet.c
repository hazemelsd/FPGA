#include "centrale_dcc.h"
#include "xgpio.h"
#include "xparameters.h"

#include <stdint.h>


#include "sleep.h"



XGpio gpio_leds, gpio_inputs;


// Lecture des interrupteurs
int lire_switches() {
    return XGpio_DiscreteRead(&gpio_inputs, 1) & 0x7FFF;
}

// Génère une trame DCC complète à partir de l'adresse et de la commande
uint64_t construire_trame(uint8_t loco_addr, int commande) {
    const uint16_t preambule = 0x3FFF;
    const uint8_t start_bit = 0;
    const uint8_t stop_bit = 1;

    uint8_t cmd_1 = (commande >> 8) & 0xFF;
    uint8_t cmd_2 = commande & 0xFF;
    uint8_t crc = loco_addr ^ cmd_1 ^ cmd_2;

    uint64_t trame = 0;

    uint64_t segment_preambule = ((uint64_t)preambule) << 37;
    uint64_t segment_addr      = ((uint64_t)loco_addr) << 28;
    uint64_t segment_cmd1      = ((uint64_t)cmd_1) << 19;
    uint64_t segment_cmd2      = ((uint64_t)cmd_2) << 10;
    uint64_t segment_crc       = ((uint64_t)crc) << 1;

    trame = segment_preambule
          | ((uint64_t)start_bit << 36)
          | segment_addr
          | ((uint64_t)start_bit << 27)
          | segment_cmd1
          | ((uint64_t)start_bit << 18)
          | segment_cmd2
          | ((uint64_t)start_bit << 9)
          | segment_crc
          | stop_bit;

    return trame;
}



// Génère une commande (phares, sons, etc.) selon DCC
int encoder_fonctions(int bits_fonctions, int mode) {
    int commande = 0;

    switch (mode) {
        case 1: {
            uint8_t header = 0b10000000;
            commande = ((header | (bits_fonctions & 0x1F)) << 8);
            break;
        }
        case 2: {
            uint8_t header = 0b10100000;
            commande = ((header | (bits_fonctions & 0x1F)) << 8);
            break;
        }
        case 3: {
            uint8_t header = 0b11011110;
            commande = (header << 8) | (bits_fonctions & 0xFF);
            break;
        }
        default:
            commande = 0;
    }

    return commande;
}



// Lecture du bouton droit pour changer de mode de commande
int lire_mode_commande() {
    static int precedent_etat = 0;
    static int mode = 0;

    // Lecture du bouton droit
    int etat_actuel = XGpio_DiscreteRead(&gpio_inputs, 2) & 0x1;

    // Détection de changement d'état
    if (etat_actuel != precedent_etat) {
        usleep(20000);

        // Lecture après délai
        etat_actuel = XGpio_DiscreteRead(&gpio_inputs, 2) & 0x1;
        if (etat_actuel != precedent_etat) {
            precedent_etat = etat_actuel;

            if (etat_actuel) {
                mode = (mode + 1) % 4;
            }
        }
    }

    return mode;
}


// Retourne une commande de vitesse
int encoder_vitesse(int vitesse, int sens) {
    static const int table_vitesse[33] = {
        0b00000, 0b00010, 0b10010, 0b00011, 0b10011, 0b00100, 0b10100, 0b00101,
        0b10101, 0b00110, 0b10110, 0b00111, 0b10111, 0b01000, 0b11000, 0b01001,
        0b11001, 0b01010, 0b11010, 0b01011, 0b11011, 0b01100, 0b11100, 0b01101,
        0b11101, 0b01110, 0b11110, 0b01111, 0b11111, 0b00000, 0b10000, 0b00001, 0b10001
    };

    int code = table_vitesse[vitesse];
    return ((0b01000000 | (sens << 5) | code) << 8);
}

// Lecture du bouton gauche pour changer l'adresse de locomotive
int lire_adresse() {
    static int adresse = 0;
    static int precedent_etat = 0;

    // Lecture du bouton gauche
    int etat_actuel = (XGpio_DiscreteRead(&gpio_inputs, 2) >> 2) & 0x1;

    // Détection de changement d'état
    if (etat_actuel != precedent_etat) {
        usleep(20000);

        // Lecture après délai
        etat_actuel = (XGpio_DiscreteRead(&gpio_inputs, 2) >> 2) & 0x1;
        if (etat_actuel != precedent_etat) {
            precedent_etat = etat_actuel;

            if (etat_actuel) {
                adresse = (adresse + 1) % 9;
            }
        }
    }

    return adresse;
}


// Vérifie si le bouton central est pressé (validation)
int bouton_validation_presse() {
    static int precedent_etat = 0;
    int validation = 0;

    // Lecture du bouton central
    int etat_actuel = (XGpio_DiscreteRead(&gpio_inputs, 2) >> 1) & 0x1;

    // Détection de changement d'état
    if (etat_actuel != precedent_etat) {
        usleep(20000);

        // Lecture après délai
        etat_actuel = (XGpio_DiscreteRead(&gpio_inputs, 2) >> 1) & 0x1;
        if (etat_actuel != precedent_etat) {
            precedent_etat = etat_actuel;

            if (etat_actuel) {
                validation = 1;
            }
        }
    }

    return validation;
}



int main() {
    // Initialisation des GPIO
    XGpio_Initialize(&gpio_inputs, XPAR_BOUTONS_DEVICE_ID);
    XGpio_Initialize(&gpio_leds, XPAR_LED_DEVICE_ID);

    // Configuration des directions : entrées/sorties
    XGpio_SetDataDirection(&gpio_inputs, 1, 0xFFFF);  // switches en entrée
    XGpio_SetDataDirection(&gpio_inputs, 2, 0x000F);  // boutons en entrée
    XGpio_SetDataDirection(&gpio_leds, 1, 0x0000);    // LEDs en sortie

    while (1) {
        // Lecture des switches
        int etat_switches = lire_switches();
        int vitesse = etat_switches & 0x1F;
        int direction = (etat_switches >> 5) & 0x1;

        // Lecture des entrées utilisateur
        int mode = lire_mode_commande();
        int adresse = lire_adresse();
        int commande = 0;

        // Génération de la commande vitesse si vitesse non nulle
        if (vitesse != 0) {
            commande = encoder_vitesse(vitesse, direction);
        }

        if (mode != 0) {
            int fonctions = (mode == 3)
                ? ((etat_switches >> 7) & 0xFF)
                : ((etat_switches >> 7) & 0x1F);

            if (fonctions != 0) {
                commande = encoder_fonctions(fonctions, mode);
            }
        }

        uint16_t etat_leds = (mode << 14) | ((adresse & 0xF) << 7) | (vitesse & 0x7F);
        XGpio_DiscreteWrite(&gpio_leds, 1, etat_leds);

        // Envoi de la trame si validation
        if (bouton_validation_presse()) {
            uint64_t trame = construire_trame(adresse, commande);
            uint32_t lower = (uint32_t)(trame & 0xFFFFFFFF);
            uint32_t upper = (uint32_t)((trame >> 32) & 0x7FFFF);

            CENTRALE_DCC_mWriteReg(XPAR_CENTRALE_DCC_0_S00_AXI_BASEADDR, 0, lower);
            CENTRALE_DCC_mWriteReg(
                XPAR_CENTRALE_DCC_0_S00_AXI_BASEADDR,
                CENTRALE_DCC_S00_AXI_SLV_REG1_OFFSET,
                upper
            );
        }

        usleep(10000); // temporisation
    }

    return 0;
}

