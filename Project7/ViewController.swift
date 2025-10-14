//
//  ViewController.swift
//  Project7
//
//  Created by Philip Janzel Paradeza on 2025-09-24.
//

import UIKit

class ViewController: UITableViewController {
    var petitions = [Petition]()
    var filteredPetitions = [Petition]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        let creditButton = UIBarButtonItem(title: "Credits", style: .plain, target: self, action: #selector(showCredits))
        let filterButton = UIBarButtonItem(title: "Filter", style: .plain, target: self, action: #selector(showFilterBar))
        self.navigationItem.rightBarButtonItem = creditButton
        self.navigationItem.leftBarButtonItem = filterButton
        performSelector(inBackground: #selector(fetchJSON), with: nil)
    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredPetitions.count
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        let petition = filteredPetitions[indexPath.row]
        cell.textLabel?.text = petition.title
        cell.detailTextLabel?.text = petition.body
        return cell
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let vc = DetailViewController()
        vc.detailItem = filteredPetitions[indexPath.row]
        navigationController?.pushViewController(vc, animated: true)
    }
    @objc func fetchJSON(){
        let urlString: String
        if navigationController?.tabBarItem.tag == 0 {
            urlString = "https://www.hackingwithswift.com/samples/petitions-1.json"
        } else {
            urlString = "https://www.hackingwithswift.com/samples/petitions-2.json"
        }
        if let url = URL(string: urlString){
            if let data = try? Data(contentsOf: url){
                parse(json: data)
                return
            }
        }
        performSelector(onMainThread: #selector(showError), with: nil, waitUntilDone: false)
    }
    func parse(json: Data){
        let decoder = JSONDecoder()
        if let jsonPetitions = try? decoder.decode(Petitions.self, from: json){
            petitions = jsonPetitions.results
            filteredPetitions = petitions
            tableView.performSelector(onMainThread: #selector(UITableView.reloadData), with: nil, waitUntilDone: false)
        } else {
            performSelector(onMainThread: #selector(showError), with: nil, waitUntilDone: false)
        }
    }
    
    @objc func showError(){
        let ac = UIAlertController(title: "loading error", message: "problem please cehck your connection", preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: "OK", style: .default))
        self.present(ac, animated: true)
    }

    @objc func showCredits(){
        print("ogrotgh")
        let ac = UIAlertController(title: "crdeits", message: "the data comes from the We The People API of the Whitehouse.", preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: "OK", style: .default))
        self.present(ac, animated: true)
    }
    
    @objc func showFilterBar(){
        let ac = UIAlertController(title: "Filter Results", message: "Enter string", preferredStyle: .alert)
        ac.addTextField()
        let cancelAction = UIAlertAction(title: "cancel", style: .cancel)
        let submitAction = UIAlertAction(title: "submit", style: .default){(_) in
            if let inputTextField = ac.textFields?.first, let userInput = inputTextField.text, !userInput.isEmpty {
                DispatchQueue.global(qos: .userInteractive).async{
                    self.filteredPetitions = self.petitions.filter{$0.title.contains(userInput) || $0.body.contains(userInput)}
                    self.tableView.performSelector(onMainThread: #selector(UITableView.reloadData), with: nil, waitUntilDone: false)
                }
            } else {
                print("no ionoput")
            }
        }
        ac.addAction(submitAction)
        ac.addAction(cancelAction)
        self.present(ac,animated: true)
    }
    
}

