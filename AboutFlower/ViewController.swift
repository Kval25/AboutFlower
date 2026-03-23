//
//  ViewController.swift
//  AboutFlower
//
//  Created by REAL  on 23/03/26.
//

import UIKit
import CoreML
import Vision

class ViewController: UIViewController,UIImagePickerControllerDelegate,UINavigationControllerDelegate {
    
    @IBOutlet weak var imageView: UIImageView!
    let imagePicker = UIImagePickerController()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        imagePicker.delegate = self
        imagePicker.sourceType = .photoLibrary
        imagePicker.allowsEditing = true
    }
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let userPickedImage = info[.originalImage] as? UIImage{
            imageView.image = userPickedImage
             guard let ciimage = CIImage(image: userPickedImage)else{
                fatalError("failed to convert")
            }
            picker.dismiss(animated: true,completion: nil)
            
            detect(image: ciimage)
            
            
        }
    }
    
    func detect(image: CIImage){
        
        let config = MLModelConfiguration()
        
        guard let coreMlModel = try? FlowerClassifier(configuration: config).model else {
            print("Failed to load model")
            return
        }
        
        guard let model = try? VNCoreMLModel(for: coreMlModel) else {
            print("Failed to create VNCoreMLModel")
            return
        }
        
        let request = VNCoreMLRequest(model: model) { request, error in
            
            guard let results = request.results as? [VNClassificationObservation],
                  let firstResult = results.first else {
                print("No results")
                return
            }
            
            DispatchQueue.main.async {
                self.navigationItem.title = "\(firstResult.identifier) (\(Int(firstResult.confidence * 100))%)"
            }
        }
        request.imageCropAndScaleOption = .centerCrop
        
        let handler = VNImageRequestHandler(ciImage: image)
        
        do {
            try handler.perform([request])
        } catch {
            print(error)
        }
    }


    @IBAction func cameraTapped(_ sender: Any) {
        present(imagePicker, animated: true, completion: nil)
    }
}


