//
//  GameSceneAbertura.swift
//  SpriteKitFoundationEMTemplate
//
//  Created by Ricardo Almeida Venieris on 29/07/25.
//

import SpriteKit
import GameplayKit
import SwiftUI

class GameSceneAbertura: SKScene {
    
        // Cenário
    var cenario:Cenario!
    override func didMove(to view: SKView) {
        
        /// Define que o ponto zero do plano que representa onde os elementos ficam é o meio da tela
        self.anchorPoint = .init(x: 0.5, y: 0.5)
    
        // Colocar o cenário na tela
        cenario = Cenario(screenFrame: self.frame)
        addChild(cenario)
        
        //Adiciona a Mensagem
        addLabelToqueNaTela()

        
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        gotoNextScene()
    }

    func addLabelToqueNaTela() {
        let label1 = SKLabelNode(text: "Svizzera")

        let label = SKLabelNode(text: "Toque na tela para começar")
        label.fontSize = 30
        label.fontColor = #colorLiteral(red: 0.2686632276, green: 0.3191784322, blue: 0.5037407279, alpha: 1)
        label.fontName = "SFPro-TextBold"
        label.position.y -= 10
        label1.fontSize = 40
        label1.fontColor = #colorLiteral(red: 0.2686632276, green: 0.3191784322, blue: 0.5037407279, alpha: 1)
        label1.fontName = "SFPro-TextBold"
        label1.position.y -= -50
        addChild(label)
        addChild(label1)
    }
    
    func gotoNextScene() {
        guard let view else { return }
        let nextScene = GameScene(size: self.size)
        nextScene.scaleMode = .aspectFill
        view.presentScene(nextScene, transition: SKTransition.fade(withDuration: 1.0))

    }

}




#Preview {
    ContentView(sceneClass: GameSceneAbertura.self)
}
